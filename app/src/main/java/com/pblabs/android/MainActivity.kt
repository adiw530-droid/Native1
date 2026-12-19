package com.pblabs.android

import android.graphics.Color
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.SystemBarStyle
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawing
import androidx.compose.material3.Scaffold
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.compose.rememberNavController
import com.pblabs.android.ui.MainViewModel
import com.pblabs.android.ui.screens.AssetLoadingScreen
import com.pblabs.android.ui.screens.AuthScreen
import com.pblabs.android.ui.screens.FoundationReadyScreen
import com.pblabs.android.ui.screens.GameWebViewScreen
import com.pblabs.android.ui.screens.ROUTE_AUTH
import com.pblabs.android.ui.screens.ROUTE_FOUNDATION_READY
import com.pblabs.android.ui.screens.ROUTE_GAME_WEBVIEW
import com.pblabs.android.ui.screens.ROUTE_LOADING
import com.pblabs.android.ui.screens.ROUTE_SPLASH
import com.pblabs.android.ui.screens.SplashScreen
import com.pblabs.android.ui.theme.PBLabsTheme

class MainActivity : ComponentActivity() {
  override fun onCreate(savedInstanceState: Bundle?) {
    super.onCreate(savedInstanceState)
    enableEdgeToEdge(
      statusBarStyle = SystemBarStyle.dark(Color.TRANSPARENT),
      navigationBarStyle = SystemBarStyle.dark(Color.TRANSPARENT),
    )
    setContent {
      PBLabsTheme {
        val vm: MainViewModel = viewModel()
        val state by vm.uiState.collectAsStateWithLifecycle()
        val navController = rememberNavController()

        LaunchedEffect(state.currentRoute) {
          val active = navController.currentDestination?.route
          if (active != state.currentRoute) {
            navController.navigate(state.currentRoute) {
              popUpTo(0) { inclusive = true }
              launchSingleTop = true
            }
          }
        }

        Scaffold(
          modifier = Modifier.fillMaxSize(),
          contentWindowInsets = WindowInsets.safeDrawing,
        ) { innerPadding ->
          NavHost(
            navController = navController,
            startDestination = ROUTE_SPLASH,
            modifier = Modifier.fillMaxSize().padding(innerPadding),
          ) {
            composable(ROUTE_SPLASH) {
              SplashScreen(
                compatReport = state.compatReport,
                onRetryCompat = vm::runStartupChecks,
              )
            }
            composable(ROUTE_AUTH) {
              AuthScreen(
                isLoading = state.isAuthLoading,
                errorMessage = state.authError,
                configMissing = state.configErrors.isNotEmpty(),
                onLogin = vm::login,
                onRegister = vm::register,
              )
            }
            composable(ROUTE_LOADING) {
              AssetLoadingScreen(
                progress = state.assetProgress,
                onRetry = vm::startAssetSync,
                onSignOut = vm::signOut,
              )
            }
            composable(ROUTE_FOUNDATION_READY) {
              FoundationReadyScreen(
                nickname = state.activeSession?.nickname.orEmpty(),
                compatReport = state.compatReport,
                thermalReading = state.thermalReading,
                onRecheckAssets = vm::startAssetSync,
                onSignOut = vm::signOut,
              )
            }
            composable(ROUTE_GAME_WEBVIEW) {
              val holder = state.webViewSession
              if (holder != null) {
                GameWebViewScreen(
                  webViewHost = holder.host,
                  bridgeController = holder.bridgeController,
                  criticalAssetError = state.criticalAssetError,
                  onRecoverHost = vm::recoverWebViewSession,
                  onRecheckAssets = vm::startAssetSync,
                  onSignOut = vm::signOut,
                )
              }
            }
          }
        }
      }
    }
  }
}
