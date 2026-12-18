package com.pblabs.android.ui.screens

import androidx.compose.animation.core.RepeatMode
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.tween
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.widthIn
import androidx.compose.material3.Button
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import com.pblabs.android.R
import com.pblabs.android.runtime.CompatibilityReport
import com.pblabs.android.ui.components.PblabsBrandLogo

const val ROUTE_SPLASH = "splash"

/**
 * Splash screen sesuai ketentuan: hanya menampilkan logo PBLabs secara elegan dan bersih,
 * tanpa hero, karakter, atau dekorasi berlebihan. Hanya menampilkan aksi jika ada blocker kompatibilitas fatal.
 */
@Composable
fun SplashScreen(
  compatReport: CompatibilityReport?,
  onRetryCompat: () -> Unit,
  modifier: Modifier = Modifier,
) {
  val transition = rememberInfiniteTransition(label = "splash_logo_glow")
  val pulseAlpha by
    transition.animateFloat(
      initialValue = 0.86f,
      targetValue = 1.0f,
      animationSpec = infiniteRepeatable(tween(1100), RepeatMode.Reverse),
      label = "logo_alpha",
    )
  val amber = MaterialTheme.colorScheme.primary
  val bg = MaterialTheme.colorScheme.background

  Box(
    modifier =
      modifier
        .fillMaxSize()
        .background(bg)
        .drawBehind {
          drawRect(
            brush =
              Brush.radialGradient(
                colors = listOf(amber.copy(alpha = 0.12f), Color.Transparent),
                radius = size.minDimension * 0.55f,
              ),
          )
        }
        .padding(24.dp)
        .testTag("splash_screen"),
    contentAlignment = Alignment.Center,
  ) {
    val blockers = compatReport?.blockers.orEmpty()
    if (blockers.isEmpty()) {
      PblabsBrandLogo(
        size = 188.dp,
        modifier = Modifier.alpha(pulseAlpha),
      )
    } else {
      Column(
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.Center,
        modifier = Modifier.widthIn(max = 480.dp),
      ) {
        PblabsBrandLogo(size = 128.dp)
        Spacer(modifier = Modifier.height(16.dp))
        Surface(
          color = MaterialTheme.colorScheme.surface,
          shape = MaterialTheme.shapes.medium,
          tonalElevation = 4.dp,
        ) {
          Column(
            modifier = Modifier.padding(20.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
          ) {
            Text(
              text = stringResource(R.string.compat_blocker_title),
              style = MaterialTheme.typography.titleMedium,
              color = MaterialTheme.colorScheme.error,
              textAlign = TextAlign.Center,
            )
            Spacer(modifier = Modifier.height(8.dp))
            blockers.forEach { reason ->
              Text(
                text = reason,
                style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.onSurface,
                textAlign = TextAlign.Center,
              )
            }
            Spacer(modifier = Modifier.height(16.dp))
            Button(
              onClick = onRetryCompat,
              modifier = Modifier.heightIn(min = 48.dp).testTag("splash_retry_compat_button"),
            ) {
              Text(text = stringResource(R.string.compat_retry))
            }
          }
        }
      }
    }
  }
}
