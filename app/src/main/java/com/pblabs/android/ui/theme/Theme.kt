package com.pblabs.android.ui.theme

import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.darkColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color

private val PBLabsColorScheme =
  darkColorScheme(
    primary = TacticalAmber,
    onPrimary = ObsidianBg,
    primaryContainer = TacticalAmberDark,
    onPrimaryContainer = SteelText,
    secondary = MutedSteel,
    onSecondary = ObsidianBg,
    background = ObsidianBg,
    onBackground = SteelText,
    surface = ObsidianSurface,
    onSurface = SteelText,
    surfaceVariant = ObsidianCard,
    onSurfaceVariant = MutedSteel,
    outline = ObsidianBorder,
    error = TacticalCrimson,
    onError = Color.White,
  )

@Composable
fun PBLabsTheme(content: @Composable () -> Unit) {
  MaterialTheme(
    colorScheme = PBLabsColorScheme,
    typography = PBLabsTypography,
    content = content,
  )
}
