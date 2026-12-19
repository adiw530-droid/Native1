package com.pblabs.android.ui.screens

import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.widthIn
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.rounded.ErrorOutline
import androidx.compose.material.icons.rounded.WarningAmber
import androidx.compose.material3.Button
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import androidx.compose.ui.viewinterop.AndroidView
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.LifecycleEventObserver
import androidx.lifecycle.compose.LocalLifecycleOwner
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.pblabs.android.R
import com.pblabs.android.ui.components.PblabsBrandLogo
import com.pblabs.android.webview.AuthBridgeController
import com.pblabs.android.webview.BridgePhase
import com.pblabs.android.webview.PblabsWebViewHost

const val ROUTE_GAME_WEBVIEW = "game_webview"

/**
 * Host Compose untuk WebView runtime PBLabs.
 * Mempertahankan seluruh UI asli PBLabs (lobby Cross, server/channel, room, HUD, dan gameplay 3D)
 * tanpa redesign, sembari menampilkan status probe awal atau pemulihan saat kegagalan kritis terjadi.
 */
@Composable
fun GameWebViewScreen(
  webViewHost: PblabsWebViewHost,
  bridgeController: AuthBridgeController,
  criticalAssetError: String?,
  onRecoverHost: () -> Unit,
  onRecheckAssets: () -> Unit,
  onSignOut: () -> Unit,
  modifier: Modifier = Modifier,
) {
  val lifecycleOwner = LocalLifecycleOwner.current
  val bridgeStatus by bridgeController.status.collectAsStateWithLifecycle()
  val crashEvent by webViewHost.crashState.collectAsStateWithLifecycle()

  DisposableEffect(lifecycleOwner, webViewHost) {
    val observer =
      LifecycleEventObserver { _, event ->
        when (event) {
          Lifecycle.Event.ON_PAUSE -> webViewHost.onHostPause()
          Lifecycle.Event.ON_RESUME -> webViewHost.onHostResume()
          else -> Unit
        }
      }
    lifecycleOwner.lifecycle.addObserver(observer)
    onDispose {
      lifecycleOwner.lifecycle.removeObserver(observer)
    }
  }

  val hasFatalFailure =
    criticalAssetError != null ||
      crashEvent != null ||
      bridgeStatus.phase == BridgePhase.COMPAT_BLOCKED ||
      bridgeStatus.phase == BridgePhase.AUTH_FAILED

  Box(
    modifier =
      modifier
        .fillMaxSize()
        .background(MaterialTheme.colorScheme.background)
        .testTag("game_webview_screen"),
  ) {
    if (crashEvent == null && criticalAssetError == null && bridgeStatus.phase != BridgePhase.COMPAT_BLOCKED) {
      AndroidView(
        factory = { ctx -> webViewHost.getOrAttachWebView(ctx) },
        modifier = Modifier.fillMaxSize().testTag("pblabs_game_webview"),
      )
    }

    if (!hasFatalFailure &&
      (bridgeStatus.phase == BridgePhase.WAITING_PROBE || bridgeStatus.phase == BridgePhase.HANDOFF_SENT)
    ) {
      Surface(
        modifier =
          Modifier
            .align(Alignment.Center)
            .widthIn(max = 460.dp)
            .padding(24.dp)
            .testTag("webview_probing_overlay"),
        color = MaterialTheme.colorScheme.surface.copy(alpha = 0.94f),
        shape = MaterialTheme.shapes.large,
        border = BorderStroke(1.dp, MaterialTheme.colorScheme.outline),
      ) {
        Column(
          modifier = Modifier.padding(24.dp),
          verticalArrangement = Arrangement.spacedBy(12.dp),
          horizontalAlignment = Alignment.CenterHorizontally,
        ) {
          PblabsBrandLogo(size = 72.dp)
          CircularProgressIndicator(
            modifier = Modifier.size(32.dp),
            color = MaterialTheme.colorScheme.primary,
          )
          Text(
            text = stringResource(R.string.webview_probing_title),
            style = MaterialTheme.typography.titleMedium,
            color = MaterialTheme.colorScheme.primary,
          )
          Text(
            text = stringResource(R.string.webview_probing_body),
            style = MaterialTheme.typography.bodyMedium,
            color = MaterialTheme.colorScheme.onSurfaceVariant,
          )
        }
      }
    }

    if (hasFatalFailure) {
      val (title, body, allowDirectRecover) =
        when {
          crashEvent != null -> {
            val ev = crashEvent!!
            val crashMsg =
              if (ev.crashCount >= 3) {
                stringResource(R.string.webview_crash_limit, ev.crashCount)
              } else if (ev.didCrash) {
                stringResource(R.string.webview_crash_body_crashed)
              } else {
                stringResource(R.string.webview_crash_body_reclaimed)
              }
            Triple(stringResource(R.string.webview_crash_title), crashMsg, ev.crashCount < 3)
          }
          criticalAssetError != null ->
            Triple(stringResource(R.string.webview_asset_failed_title), criticalAssetError, false)
          bridgeStatus.phase == BridgePhase.COMPAT_BLOCKED ->
            Triple(
              stringResource(R.string.webview_compat_failed_title),
              bridgeStatus.blockingReasons.joinToString("\n").ifEmpty { bridgeStatus.errorMessage.orEmpty() },
              false,
            )
          else ->
            Triple(
              stringResource(R.string.webview_auth_failed_title),
              bridgeStatus.errorMessage.orEmpty(),
              true,
            )
        }

      Box(
        modifier =
          Modifier
            .fillMaxSize()
            .background(MaterialTheme.colorScheme.background.copy(alpha = 0.96f))
            .padding(24.dp)
            .testTag("webview_error_overlay"),
        contentAlignment = Alignment.Center,
      ) {
        Surface(
          modifier = Modifier.widthIn(max = 560.dp).fillMaxWidth(),
          color = MaterialTheme.colorScheme.surface,
          shape = MaterialTheme.shapes.large,
          border = BorderStroke(1.dp, MaterialTheme.colorScheme.error),
        ) {
          Column(
            modifier = Modifier.padding(24.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp),
          ) {
            Row(
              verticalAlignment = Alignment.CenterVertically,
              horizontalArrangement = Arrangement.spacedBy(10.dp),
            ) {
              Icon(
                imageVector = if (crashEvent != null) Icons.Rounded.WarningAmber else Icons.Rounded.ErrorOutline,
                contentDescription = title,
                tint = MaterialTheme.colorScheme.error,
              )
              Text(
                text = title,
                style = MaterialTheme.typography.titleLarge,
                color = MaterialTheme.colorScheme.error,
              )
            }
            Text(
              text = body,
              style = MaterialTheme.typography.bodyMedium,
              color = MaterialTheme.colorScheme.onSurface,
            )
            Spacer(modifier = Modifier.height(4.dp))
            Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
              Button(
                onClick = if (allowDirectRecover) onRecoverHost else onRecheckAssets,
                modifier = Modifier.heightIn(min = 48.dp).testTag("webview_recover_button"),
              ) {
                Text(
                  text =
                    stringResource(
                      if (allowDirectRecover) R.string.webview_recover_button else R.string.webview_back_loading,
                    ),
                )
              }
              OutlinedButton(
                onClick = onSignOut,
                modifier = Modifier.heightIn(min = 48.dp).testTag("webview_signout_button"),
              ) {
                Text(text = stringResource(R.string.loading_sign_out))
              }
            }
          }
        }
      }
    }
  }
}
