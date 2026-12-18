package com.pblabs.android.ui.screens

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
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import com.pblabs.android.R
import com.pblabs.android.assets.AssetSyncProgress
import com.pblabs.android.assets.AssetSyncStage
import com.pblabs.android.ui.components.PblabsBrandLogo

const val ROUTE_LOADING = "loading"

/**
 * Loading screen sebelum pemilihan server:
 * menggunakan identitas logo PBLabs yang sama dan hanya menampilkan persentase progres aktual
 * (ditambah tombol Coba Lagi / Ganti Akun apabila unduhan gagal).
 */
@Composable
fun AssetLoadingScreen(
  progress: AssetSyncProgress,
  onRetry: () -> Unit,
  onSignOut: () -> Unit,
  modifier: Modifier = Modifier,
) {
  Box(
    modifier =
      modifier
        .fillMaxSize()
        .background(MaterialTheme.colorScheme.background)
        .padding(24.dp)
        .testTag("asset_loading_screen"),
    contentAlignment = Alignment.Center,
  ) {
    Column(
      modifier = Modifier.widthIn(max = 460.dp).fillMaxWidth(),
      horizontalAlignment = Alignment.CenterHorizontally,
      verticalArrangement = Arrangement.Center,
    ) {
      PblabsBrandLogo(size = 148.dp)
      Spacer(modifier = Modifier.height(24.dp))

      LinearProgressIndicator(
        progress = { (progress.percent.coerceIn(0, 100)) / 100f },
        modifier = Modifier.fillMaxWidth().height(8.dp).testTag("loading_progress_bar"),
        color = MaterialTheme.colorScheme.primary,
        trackColor = MaterialTheme.colorScheme.surfaceVariant,
      )

      Spacer(modifier = Modifier.height(12.dp))

      Text(
        text = "${progress.percent.coerceIn(0, 100)}%",
        style = MaterialTheme.typography.headlineSmall,
        color = MaterialTheme.colorScheme.primary,
        modifier = Modifier.testTag("loading_percent_text"),
      )

      if (progress.stage == AssetSyncStage.FAILED && !progress.errorMessage.isNullOrBlank()) {
        Spacer(modifier = Modifier.height(12.dp))
        Text(
          text = progress.errorMessage,
          style = MaterialTheme.typography.bodyMedium,
          color = MaterialTheme.colorScheme.error,
          textAlign = TextAlign.Center,
          modifier = Modifier.testTag("loading_error_text"),
        )
        Spacer(modifier = Modifier.height(16.dp))
        Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
          Button(
            onClick = onRetry,
            modifier = Modifier.heightIn(min = 48.dp).testTag("loading_retry_button"),
          ) {
            Text(text = stringResource(R.string.loading_retry))
          }
          OutlinedButton(
            onClick = onSignOut,
            modifier = Modifier.heightIn(min = 48.dp).testTag("loading_signout_button"),
          ) {
            Text(text = stringResource(R.string.loading_sign_out))
          }
        }
      }
    }
  }
}
