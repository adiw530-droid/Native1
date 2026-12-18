package com.pblabs.android.runtime

import android.content.Context
import android.content.pm.PackageInfo
import androidx.webkit.WebViewCompat
import androidx.webkit.WebViewFeature

enum class RuntimeProbeStage {
  PRECHECK_STATIC,
  WEBVIEW_RUNTIME_VERIFIED,
}

data class CompatibilityReport(
  val webViewPackageName: String?,
  val webViewVersionName: String?,
  val chromiumMajorVersion: Int?,
  val hasWebMessageListener: Boolean,
  val hasDocumentStartScript: Boolean,
  val es2022Supported: Boolean,
  val wasmCapableByBaseline: Boolean,
  val webGl2CapableByBaseline: Boolean,
  val probeStage: RuntimeProbeStage,
  val blockers: List<String>,
) {
  val isReadyForNativeShell: Boolean get() = blockers.isEmpty()

  fun summaryText(): String {
    val pkg = webViewPackageName ?: "Tidak ada"
    val ver = webViewVersionName ?: "-"
    return "$pkg ($ver)"
  }
}

/**
 * Pemeriksaan kompatibilitas Android WebView, dukungan fitur bridge aman, dan baseline Chromium
 * untuk ES2022, WASM, dan WebGL2 sebelum memasuki layar permainan WebView.
 */
object CompatChecker {
  // Chromium >= 100 mendukung penuh ES2022, WebAssembly, WebGL2, WEB_MESSAGE_LISTENER, dan DOCUMENT_START_SCRIPT.
  private const val MIN_CHROMIUM_MAJOR = 100

  /**
   * Pra-cek statis saat startup tanpa memuat library native Chromium ke memori proses.
   * Mencegah inisialisasi WebView prematur (dan log native variations_seed_loader pada emulator)
   * sebelum layar permainan WebView benar-benar dibuka.
   */
  fun inspect(context: Context): CompatibilityReport {
    val pkg: PackageInfo? = runCatching { WebViewCompat.getCurrentWebViewPackage(context) }.getOrNull()
    val major = parseMajorVersion(pkg?.versionName)
    val baselineFeaturesSupported = pkg != null && (major == null || major >= MIN_CHROMIUM_MAJOR)
    return evaluate(
      webViewPackageName = pkg?.packageName,
      webViewVersionName = pkg?.versionName,
      hasWebMessageListener = baselineFeaturesSupported,
      hasDocumentStartScript = baselineFeaturesSupported,
    )
  }

  /**
   * Verifikasi fitur runtime WebView penuh (dipanggil saat runtime WebView dipasang).
   */
  fun inspectRuntimeFeatures(context: Context): CompatibilityReport {
    val pkg: PackageInfo? = runCatching { WebViewCompat.getCurrentWebViewPackage(context) }.getOrNull()
    val hasMsgListener = runCatching { WebViewFeature.isFeatureSupported(WebViewFeature.WEB_MESSAGE_LISTENER) }.getOrDefault(false)
    val hasDocStart = runCatching { WebViewFeature.isFeatureSupported(WebViewFeature.DOCUMENT_START_SCRIPT) }.getOrDefault(false)
    return evaluate(
      webViewPackageName = pkg?.packageName,
      webViewVersionName = pkg?.versionName,
      hasWebMessageListener = hasMsgListener,
      hasDocumentStartScript = hasDocStart,
      probeStage = RuntimeProbeStage.WEBVIEW_RUNTIME_VERIFIED,
    )
  }

  fun evaluate(
    webViewPackageName: String?,
    webViewVersionName: String?,
    hasWebMessageListener: Boolean,
    hasDocumentStartScript: Boolean,
    probeStage: RuntimeProbeStage = RuntimeProbeStage.PRECHECK_STATIC,
  ): CompatibilityReport {
    val major = parseMajorVersion(webViewVersionName)
    val blockers = mutableListOf<String>()

    if (webViewPackageName.isNullOrBlank()) {
      blockers += "Android System WebView tidak terpasang pada perangkat ini."
    } else if (major != null && major < MIN_CHROMIUM_MAJOR) {
      blockers += "Versi WebView ($webViewVersionName) terlalu lama; perbarui Android System WebView."
    }

    if (!hasWebMessageListener) {
      blockers += "Fitur keamanan WebView WEB_MESSAGE_LISTENER tidak didukung."
    }

    val baselineOk = webViewPackageName != null && (major == null || major >= MIN_CHROMIUM_MAJOR)
    return CompatibilityReport(
      webViewPackageName = webViewPackageName,
      webViewVersionName = webViewVersionName,
      chromiumMajorVersion = major,
      hasWebMessageListener = hasWebMessageListener,
      hasDocumentStartScript = hasDocumentStartScript,
      es2022Supported = baselineOk,
      wasmCapableByBaseline = baselineOk,
      webGl2CapableByBaseline = baselineOk,
      probeStage = probeStage,
      blockers = blockers,
    )
  }

  fun parseMajorVersion(versionName: String?): Int? {
    if (versionName.isNullOrBlank()) return null
    val firstToken = versionName.trim().substringBefore('.').takeWhile { it.isDigit() }
    return firstToken.toIntOrNull()
  }
}
