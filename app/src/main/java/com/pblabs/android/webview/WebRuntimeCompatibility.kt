package com.pblabs.android.webview

import android.os.SystemClock
import org.json.JSONObject

data class WebRuntimeProbeResult(
  val webgl2Supported: Boolean,
  val wasmSupported: Boolean,
  val es2022Supported: Boolean,
  val frontendResourcesReady: Boolean,
  val rendererInfo: String,
  val errorMessage: String?,
  val probedAtElapsedMs: Long,
) {
  val isCompatible: Boolean
    get() = webgl2Supported && wasmSupported && es2022Supported && frontendResourcesReady

  fun blockingReasons(): List<String> = WebRuntimeCompatibility.evaluate(this)
}

/**
 * Parser dan evaluator probe kompatibilitas aktual di dalam WebView (WebGL2, WebAssembly, ES2022,
 * dan kesiapan resource DOM frontend PBLabs).
 */
object WebRuntimeCompatibility {
  fun parseProbeJson(
    rawJson: String,
    monotonicClockMs: () -> Long = { SystemClock.elapsedRealtime() },
  ): WebRuntimeProbeResult? {
    val json = runCatching { JSONObject(rawJson) }.getOrNull() ?: return null
    if (json.optString("type", "") != "PROBE_RESULT") return null
    if (!json.has("webgl2Supported") || !json.has("wasmSupported") ||
      !json.has("es2022Supported") || !json.has("frontendResourcesReady")
    ) {
      return null
    }
    val errorMsg = (json.opt("error") as? String)?.trim()?.takeIf { it.isNotEmpty() }
    return WebRuntimeProbeResult(
      webgl2Supported = json.optBoolean("webgl2Supported", false),
      wasmSupported = json.optBoolean("wasmSupported", false),
      es2022Supported = json.optBoolean("es2022Supported", false),
      frontendResourcesReady = json.optBoolean("frontendResourcesReady", false),
      rendererInfo = json.optString("rendererInfo", "").trim(),
      errorMessage = errorMsg,
      probedAtElapsedMs = monotonicClockMs(),
    )
  }

  fun evaluate(probe: WebRuntimeProbeResult): List<String> {
    val reasons = mutableListOf<String>()
    if (!probe.webgl2Supported) {
      reasons += "Konteks WebGL2 tidak didukung atau gagal diinisialisasi di WebView."
    }
    if (!probe.wasmSupported) {
      reasons += "Runtime WebAssembly (Rapier WASM) gagal dikompilasi/diinstansiasi."
    }
    if (!probe.es2022Supported) {
      reasons += "Fitur JavaScript ES2022 tidak didukung sepenuhnya oleh engine WebView."
    }
    if (!probe.frontendResourcesReady) {
      reasons += "Resource frontend inti PBLabs gagal dimuat di origin lokal."
    }
    val extra = probe.errorMessage
    if (!extra.isNullOrBlank() && reasons.isEmpty()) {
      reasons += extra
    }
    return reasons
  }
}
