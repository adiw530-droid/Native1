package com.pblabs.android.ui

import android.app.Application
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import com.pblabs.android.assets.AssetCacheManager
import com.pblabs.android.assets.AssetSyncProgress
import com.pblabs.android.assets.AssetSyncResult
import com.pblabs.android.assets.AssetSyncStage
import com.pblabs.android.config.PblabsConfig
import com.pblabs.android.network.AuthRepository
import com.pblabs.android.network.AuthResponse
import com.pblabs.android.runtime.CompatChecker
import com.pblabs.android.runtime.CompatibilityReport
import com.pblabs.android.runtime.ThermalMonitor
import com.pblabs.android.runtime.ThermalReading
import com.pblabs.android.security.AuthSession
import com.pblabs.android.security.CryptoTokenStore
import com.pblabs.android.ui.screens.ROUTE_AUTH
import com.pblabs.android.ui.screens.ROUTE_FOUNDATION_READY
import com.pblabs.android.ui.screens.ROUTE_LOADING
import com.pblabs.android.ui.screens.ROUTE_SPLASH
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

data class AppUiState(
  val currentRoute: String = ROUTE_SPLASH,
  val compatReport: CompatibilityReport? = null,
  val thermalReading: ThermalReading? = null,
  val activeSession: AuthSession? = null,
  val isAuthLoading: Boolean = false,
  val authError: String? = null,
  val configErrors: List<String> = emptyList(),
  val assetProgress: AssetSyncProgress = AssetSyncProgress(AssetSyncStage.IDLE, 0, 0L, 0L),
)

class MainViewModel(application: Application) : AndroidViewModel(application) {
  private val config = PblabsConfig.fromBuildConfig()
  private val tokenStore = CryptoTokenStore(application)
  private val authRepository = AuthRepository()
  private val assetCacheManager = AssetCacheManager(application)
  private val thermalMonitor = ThermalMonitor(application)

  private val _uiState =
    MutableStateFlow(
      AppUiState(configErrors = config.validate()),
    )
  val uiState: StateFlow<AppUiState> = _uiState.asStateFlow()

  init {
    runStartupChecks()
  }

  fun runStartupChecks() {
    viewModelScope.launch {
      val (report, thermal) =
        withContext(Dispatchers.IO) {
          CompatChecker.inspect(getApplication()) to thermalMonitor.read()
        }
      _uiState.update { it.copy(compatReport = report, thermalReading = thermal) }

      if (!report.isReadyForNativeShell) {
        _uiState.update { it.copy(currentRoute = ROUTE_SPLASH) }
        return@launch
      }

      delay(700L)
      val existing = tokenStore.loadSession()
      if (existing != null) {
        _uiState.update {
          it.copy(
            activeSession = existing,
            currentRoute = ROUTE_LOADING,
            authError = null,
          )
        }
        startAssetSync()
      } else {
        _uiState.update {
          it.copy(
            activeSession = null,
            currentRoute = ROUTE_AUTH,
          )
        }
      }
    }
  }

  fun login(username: String, password: String) {
    val cleanUser = username.trim()
    if (cleanUser.isEmpty() || password.isEmpty()) {
      _uiState.update { it.copy(authError = "Nama pengguna dan kata sandi wajib diisi.") }
      return
    }
    if (!PblabsConfig.isValidBackendUrl(config.baseUrl)) {
      _uiState.update { it.copy(authError = "URL server backend belum valid atau bukan HTTPS.") }
      return
    }
    viewModelScope.launch {
      _uiState.update { it.copy(isAuthLoading = true, authError = null) }
      when (val res = authRepository.login(config.baseUrl, cleanUser, password)) {
        is AuthResponse.Success -> {
          tokenStore.saveSession(res.session)
          _uiState.update {
            it.copy(
              isAuthLoading = false,
              activeSession = res.session,
              currentRoute = ROUTE_LOADING,
              authError = null,
            )
          }
          startAssetSync()
        }
        is AuthResponse.Failure -> {
          _uiState.update { it.copy(isAuthLoading = false, authError = res.message) }
        }
      }
    }
  }

  fun register(username: String, password: String, email: String) {
    val cleanUser = username.trim()
    if (cleanUser.isEmpty() || password.isEmpty()) {
      _uiState.update { it.copy(authError = "Nama pengguna dan kata sandi wajib diisi.") }
      return
    }
    if (!PblabsConfig.isValidBackendUrl(config.baseUrl)) {
      _uiState.update { it.copy(authError = "URL server backend belum valid atau bukan HTTPS.") }
      return
    }
    viewModelScope.launch {
      _uiState.update { it.copy(isAuthLoading = true, authError = null) }
      when (val res = authRepository.register(config.baseUrl, cleanUser, password, email)) {
        is AuthResponse.Success -> {
          tokenStore.saveSession(res.session)
          _uiState.update {
            it.copy(
              isAuthLoading = false,
              activeSession = res.session,
              currentRoute = ROUTE_LOADING,
              authError = null,
            )
          }
          startAssetSync()
        }
        is AuthResponse.Failure -> {
          _uiState.update { it.copy(isAuthLoading = false, authError = res.message) }
        }
      }
    }
  }

  fun startAssetSync() {
    viewModelScope.launch {
      _uiState.update {
        it.copy(
          currentRoute = ROUTE_LOADING,
          assetProgress = AssetSyncProgress(AssetSyncStage.VERIFYING_MANIFEST, 0, 0L, 0L),
        )
      }
      val result =
        assetCacheManager.syncAssets(config, tokenStore) { progress ->
          _uiState.update { it.copy(assetProgress = progress) }
        }
      if (result is AssetSyncResult.Ready) {
        _uiState.update {
          it.copy(
            thermalReading = thermalMonitor.read(),
            currentRoute = ROUTE_FOUNDATION_READY,
          )
        }
      }
    }
  }

  fun signOut() {
    viewModelScope.launch {
      tokenStore.clearSession()
      _uiState.update {
        it.copy(
          activeSession = null,
          authError = null,
          assetProgress = AssetSyncProgress(AssetSyncStage.IDLE, 0, 0L, 0L),
          currentRoute = ROUTE_AUTH,
        )
      }
    }
  }
}
