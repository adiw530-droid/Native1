package com.pblabs.android.ui

import android.app.Application
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import com.pblabs.android.assets.AssetCacheManager
import com.pblabs.android.assets.AssetSyncProgress
import com.pblabs.android.assets.AssetSyncResult
import com.pblabs.android.assets.AssetSyncStage
import com.pblabs.android.assets.VerifiedAssetManifest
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
import com.pblabs.android.ui.screens.ROUTE_GAME_WEBVIEW
import com.pblabs.android.ui.screens.ROUTE_LOADING
import com.pblabs.android.ui.screens.ROUTE_SPLASH
import com.pblabs.android.webview.AuthBridgeController
import com.pblabs.android.webview.PblabsWebViewAssetInterceptor
import com.pblabs.android.webview.PblabsWebViewHost
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

data class GameWebViewSessionHolder(
  val host: PblabsWebViewHost,
  val bridgeController: AuthBridgeController,
)

data class AppUiState(
  val currentRoute: String = ROUTE_SPLASH,
  val compatReport: CompatibilityReport? = null,
  val thermalReading: ThermalReading? = null,
  val activeSession: AuthSession? = null,
  val isAuthLoading: Boolean = false,
  val authError: String? = null,
  val configErrors: List<String> = emptyList(),
  val assetProgress: AssetSyncProgress = AssetSyncProgress(AssetSyncStage.IDLE, 0, 0L, 0L),
  val webViewSession: GameWebViewSessionHolder? = null,
  val criticalAssetError: String? = null,
)

class MainViewModel(application: Application) : AndroidViewModel(application) {
  private val config = PblabsConfig.fromBuildConfig()
  private val tokenStore = CryptoTokenStore(application)
  private val authRepository = AuthRepository()
  private val assetCacheManager = AssetCacheManager(application)
  private val thermalMonitor = ThermalMonitor(application)
  private var lastVerifiedManifest: VerifiedAssetManifest? = null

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
    disposeWebViewRuntime()
    viewModelScope.launch {
      _uiState.update {
        it.copy(
          currentRoute = ROUTE_LOADING,
          criticalAssetError = null,
          assetProgress = AssetSyncProgress(AssetSyncStage.VERIFYING_MANIFEST, 0, 0L, 0L),
        )
      }
      val result =
        assetCacheManager.syncAssets(config, tokenStore) { progress ->
          _uiState.update { it.copy(assetProgress = progress) }
        }
      if (result is AssetSyncResult.Ready) {
        val verifiedManifest = result.verifiedManifest
        val activeSession = _uiState.value.activeSession ?: tokenStore.loadSession()
        if (config.validate().isNotEmpty() || verifiedManifest == null || activeSession == null) {
          _uiState.update {
            it.copy(
              assetProgress =
                AssetSyncProgress(
                  AssetSyncStage.FAILED,
                  0,
                  0L,
                  0L,
                  errorMessage = "Manifest terverifikasi atau konfigurasi runtime belum lengkap.",
                ),
            )
          }
          return@launch
        }
        lastVerifiedManifest = verifiedManifest
        launchWebViewSession(activeSession, verifiedManifest)
      }
    }
  }

  fun recoverWebViewSession() {
    val session = _uiState.value.activeSession
    val manifest = lastVerifiedManifest
    if (session == null || manifest == null || config.validate().isNotEmpty()) {
      startAssetSync()
      return
    }
    disposeWebViewRuntime()
    launchWebViewSession(session, manifest)
  }

  private fun launchWebViewSession(session: AuthSession, manifest: VerifiedAssetManifest) {
    disposeWebViewRuntime()
    val bridge =
      AuthBridgeController(
        config = config,
        initialSession = session,
        scope = viewModelScope,
        onUserExit = { signOut() },
      )
    val onCritical: (String, String) -> Unit = { path, reason ->
      _uiState.update { state ->
        if (state.criticalAssetError != null) state
        else state.copy(criticalAssetError = "Aset gameplay kritis [$path] bermasalah: $reason")
      }
    }
    val interceptor =
      PblabsWebViewAssetInterceptor(
        context = getApplication(),
        assetCacheManager = assetCacheManager,
        verifiedManifest = manifest,
        config = config,
        onCriticalAssetFailure = onCritical,
      )
    val host =
      PblabsWebViewHost(
        assetInterceptor = interceptor,
        bridgeController = bridge,
        onCriticalAssetError = onCritical,
      )
    _uiState.update {
      it.copy(
        thermalReading = thermalMonitor.read(),
        webViewSession = GameWebViewSessionHolder(host = host, bridgeController = bridge),
        criticalAssetError = null,
        currentRoute = ROUTE_GAME_WEBVIEW,
      )
    }
  }

  private fun disposeWebViewRuntime() {
    _uiState.value.webViewSession?.host?.dispose()
    _uiState.update { it.copy(webViewSession = null, criticalAssetError = null) }
  }

  fun signOut() {
    disposeWebViewRuntime()
    lastVerifiedManifest = null
    viewModelScope.launch {
      tokenStore.clearSession()
      _uiState.update {
        it.copy(
          activeSession = null,
          authError = null,
          assetProgress = AssetSyncProgress(AssetSyncStage.IDLE, 0, 0L, 0L),
          criticalAssetError = null,
          currentRoute = ROUTE_AUTH,
        )
      }
    }
  }

  override fun onCleared() {
    disposeWebViewRuntime()
    super.onCleared()
  }
}
