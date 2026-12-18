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
import androidx.compose.foundation.layout.widthIn
import androidx.compose.material3.Button
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.unit.dp
import com.pblabs.android.R
import com.pblabs.android.runtime.CompatibilityReport
import com.pblabs.android.runtime.ThermalReading
import com.pblabs.android.ui.components.PblabsBrandLogo

const val ROUTE_FOUNDATION_READY = "foundation_ready"

/**
 * Layar batas akhir Fase 1 (Android Foundation) sebelum integrasi WebView PBLabs dibuka pada Fase 2.
 */
@Composable
fun FoundationReadyScreen(
  nickname: String,
  compatReport: CompatibilityReport?,
  thermalReading: ThermalReading?,
  onRecheckAssets: () -> Unit,
  onSignOut: () -> Unit,
  modifier: Modifier = Modifier,
) {
  Box(
    modifier =
      modifier
        .fillMaxSize()
        .background(MaterialTheme.colorScheme.background)
        .padding(24.dp)
        .testTag("foundation_ready_screen"),
    contentAlignment = Alignment.Center,
  ) {
    Surface(
      modifier = Modifier.widthIn(max = 560.dp).fillMaxWidth(),
      color = MaterialTheme.colorScheme.surface,
      shape = MaterialTheme.shapes.large,
      border = BorderStroke(1.dp, MaterialTheme.colorScheme.outline),
    ) {
      Column(
        modifier = Modifier.padding(24.dp),
        verticalArrangement = Arrangement.spacedBy(10.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
      ) {
        PblabsBrandLogo(size = 84.dp)
        Text(
          text = stringResource(R.string.phase1_foundation_ready_title),
          style = MaterialTheme.typography.headlineSmall,
          color = MaterialTheme.colorScheme.primary,
        )
        Text(
          text = stringResource(R.string.phase1_foundation_ready_body),
          style = MaterialTheme.typography.bodyMedium,
          color = MaterialTheme.colorScheme.onSurfaceVariant,
        )
        Spacer(modifier = Modifier.height(4.dp))
        Text(
          text = stringResource(R.string.phase1_account_label, nickname),
          style = MaterialTheme.typography.bodyLarge,
          modifier = Modifier.fillMaxWidth(),
        )
        Text(
          text = stringResource(R.string.phase1_webview_label, compatReport?.summaryText() ?: "-"),
          style = MaterialTheme.typography.bodyMedium,
          modifier = Modifier.fillMaxWidth(),
        )
        Text(
          text = stringResource(R.string.phase1_thermal_label, thermalReading?.summaryLabel() ?: "-"),
          style = MaterialTheme.typography.bodyMedium,
          modifier = Modifier.fillMaxWidth(),
        )
        Spacer(modifier = Modifier.height(8.dp))
        Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
          Button(
            onClick = onRecheckAssets,
            modifier = Modifier.heightIn(min = 48.dp).testTag("ready_recheck_assets_button"),
          ) {
            Text(text = stringResource(R.string.phase1_recheck_assets))
          }
          OutlinedButton(
            onClick = onSignOut,
            modifier = Modifier.heightIn(min = 48.dp).testTag("ready_signout_button"),
          ) {
            Text(text = stringResource(R.string.loading_sign_out))
          }
        }
      }
    }
  }
}
