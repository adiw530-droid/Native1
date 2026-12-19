package com.pblabs.android.webview

import android.content.Context
import android.net.Uri
import android.util.Log
import android.webkit.WebResourceResponse
import androidx.webkit.WebViewAssetLoader
import com.pblabs.android.assets.AssetCacheManager
import com.pblabs.android.assets.AssetFileEntry
import com.pblabs.android.assets.AssetManifestVerifier
import com.pblabs.android.assets.VerifiedAssetManifest
import com.pblabs.android.config.PblabsConfig
import okhttp3.HttpUrl.Companion.toHttpUrlOrNull
import java.io.ByteArrayInputStream
import java.io.FileInputStream
import java.io.InputStream
import java.util.concurrent.ConcurrentHashMap

enum class AssetCriticality {
  CRITICAL_GAMEPLAY,
  NON_CRITICAL_VISUAL,
}

enum class AssetServeOutcome {
  SERVED_WEB_BUNDLE,
  SERVED_VERIFIED_ASSET,
  BLOCKED_UNCONFIGURED_OR_UNVERIFIED,
  BLOCKED_UNSAFE_PATH,
  BLOCKED_CRITICAL_FAILURE,
  IGNORED_NON_CRITICAL_MISSING,
  PASSTHROUGH_NETWORK,
}

fun interface WebBundleOpener {
  fun open(assetRelativePath: String): InputStream?
}

/**
 * Interceptor request WebView (`shouldInterceptRequest`) untuk:
 * 1) Menyajikan bundle frontend terkemas dari `assets/web/` melalui `https://app.pblabs.local/`.
 * 2) Menjembatani permintaan `/assets/...` ke cache terverifikasi `AssetCacheManager` (`noBackupFilesDir/pblabs_assets/active/`).
 * 3) Menegakkan fail-closed apabila manifest belum terverifikasi / konfigurasi build masih placeholder,
 *    memblokir kegagalan hash atau hilangnya aset gameplay kritis, serta menoleransi aset visual non-kritis.
 */
class PblabsWebViewAssetInterceptor(
  private val webBundleOpener: WebBundleOpener,
  private val assetCacheManager: AssetCacheManager,
  private val verifiedManifest: VerifiedAssetManifest?,
  private val config: PblabsConfig,
  private val allowLoopbackHttpForTest: Boolean = false,
  private val onCriticalAssetFailure: (relativePath: String, reason: String) -> Unit = { _, _ -> },
  private val onNonCriticalWarning: (relativePath: String, reason: String) -> Unit = { rel, reason ->
    Log.w(TAG, "Non-critical visual asset unavailable [$rel]: $reason")
  },
) {
  constructor(
    context: Context,
    assetCacheManager: AssetCacheManager,
    verifiedManifest: VerifiedAssetManifest?,
    config: PblabsConfig,
    onCriticalAssetFailure: (relativePath: String, reason: String) -> Unit = { _, _ -> },
    onNonCriticalWarning: (relativePath: String, reason: String) -> Unit = { rel, reason ->
      Log.w(TAG, "Non-critical visual asset unavailable [$rel]: $reason")
    },
  ) : this(
    webBundleOpener = WebBundleOpener { rel ->
      runCatching { context.assets.open("web/$rel") }.getOrNull()
    },
    assetCacheManager = assetCacheManager,
    verifiedManifest = verifiedManifest,
    config = config,
    allowLoopbackHttpForTest = false,
    onCriticalAssetFailure = onCriticalAssetFailure,
    onNonCriticalWarning = onNonCriticalWarning,
  )

  private val manifestByPath: Map<String, AssetFileEntry> =
    verifiedManifest?.files?.associateBy { it.path }.orEmpty()

  // Simpan pasangan (size, lastModified) aset yang sudah lulus verifikasi SHA-256 pada runtime sesi ini
  // untuk menghindari re-hashing berulang kali pada file besar, sambil mendeteksi modifikasi normal di sesi yang sama.
  // Catatan: lastModified dapat dipalsukan oleh penyerang dengan hak istimewa sistem file.
  private val sessionVerifiedHashes: ConcurrentHashMap<String, Pair<Long, Long>> = ConcurrentHashMap()

  private val webBundleLoader: WebViewAssetLoader =
    WebViewAssetLoader.Builder()
      .setDomain(WebOriginPolicy.APP_HOST)
      .addPathHandler(
        "/",
        WebViewAssetLoader.PathHandler { path ->
          serveWebBundlePath(path)
        },
      )
      .build()

  fun intercept(url: Uri): WebResourceResponse? {
    return interceptWithOutcome(url).response
  }

  data class InterceptResult(
    val outcome: AssetServeOutcome,
    val response: WebResourceResponse?,
  )

  fun interceptWithOutcome(url: Uri): InterceptResult {
    val scheme = url.scheme?.lowercase() ?: return InterceptResult(AssetServeOutcome.BLOCKED_UNSAFE_PATH, errorResponse(403, "Forbidden"))
    val host = url.host?.lowercase() ?: return InterceptResult(AssetServeOutcome.BLOCKED_UNSAFE_PATH, errorResponse(403, "Forbidden"))

    if (scheme != WebOriginPolicy.APP_SCHEME || host != WebOriginPolicy.APP_HOST) {
      // Hanya mengizinkan trafik jaringan ke origin backend yang terkonfigurasi, non-placeholder, dan berskema aman.
      val configValid = config.validate(allowLoopbackHttpForTest).isEmpty()
      val backendUrl = config.baseUrl.toHttpUrlOrNull()
      val backendHost = backendUrl?.host?.lowercase()
      val parsedHttp = url.toString().toHttpUrlOrNull()
      val allowedScheme =
        scheme == WebOriginPolicy.APP_SCHEME ||
          (allowLoopbackHttpForTest && scheme == "http" && (host == "127.0.0.1" || host == "localhost"))
      val defaultPort = if (scheme == WebOriginPolicy.APP_SCHEME) 443 else 80
      val effectivePort = if (url.port == -1) defaultPort else url.port
      val rawReqPath = url.encodedPath ?: ""
      val normalizedReqPath = parsedHttp?.encodedPath ?: ""
      val isAssetsPath =
        rawReqPath == "/assets" ||
          rawReqPath.startsWith("/assets/") ||
          normalizedReqPath == "/assets" ||
          normalizedReqPath.startsWith("/assets/")
      val hasBadPathChars =
        hasUnsafeEncodedSequence(rawReqPath) ||
          hasUnsafeEncodedSequence(normalizedReqPath) ||
          rawReqPath.contains('\\') ||
          normalizedReqPath.contains('\\') ||
          rawReqPath.any { it.code < 0x20 } ||
          rawReqPath.split('/').any { it == ".." } ||
          normalizedReqPath.split('/').any { it == ".." }
      if (!configValid ||
        backendUrl == null ||
        backendHost == null ||
        parsedHttp == null ||
        !allowedScheme ||
        parsedHttp.scheme != backendUrl.scheme ||
        scheme != backendUrl.scheme ||
        !url.userInfo.isNullOrEmpty() ||
        parsedHttp.username.isNotEmpty() ||
        parsedHttp.password.isNotEmpty() ||
        host != backendHost ||
        parsedHttp.host.lowercase() != backendHost ||
        effectivePort != backendUrl.port ||
        parsedHttp.port != backendUrl.port ||
        hasBadPathChars ||
        isAssetsPath
      ) {
        return InterceptResult(AssetServeOutcome.BLOCKED_UNCONFIGURED_OR_UNVERIFIED, errorResponse(403, "Blocked Origin"))
      }
      return InterceptResult(AssetServeOutcome.PASSTHROUGH_NETWORK, null)
    }

    if (!url.userInfo.isNullOrEmpty() || (url.port != -1 && url.port != 443)) {
      return InterceptResult(AssetServeOutcome.BLOCKED_UNSAFE_PATH, errorResponse(403, "Forbidden"))
    }

    val rawPath = url.encodedPath ?: "/"
    if (hasUnsafeEncodedSequence(rawPath)) {
      return InterceptResult(AssetServeOutcome.BLOCKED_UNSAFE_PATH, errorResponse(403, "Forbidden"))
    }
    if (rawPath == "/assets" || rawPath.startsWith("/assets/")) {
      val rel = rawPath.removePrefix("/assets").trimStart('/')
      return serveVerifiedGameAsset(rel)
    }

    // Tidak pernah mengekspos endpoint /api/* melalui virtual local origin (auth dilakukan Native / gateway target).
    if (rawPath == "/api" || rawPath.startsWith("/api/")) {
      return InterceptResult(AssetServeOutcome.BLOCKED_UNSAFE_PATH, errorResponse(403, "Forbidden"))
    }

    val loaderResp = webBundleLoader.shouldInterceptRequest(url)
    return if (loaderResp != null) {
      InterceptResult(AssetServeOutcome.SERVED_WEB_BUNDLE, loaderResp)
    } else {
      InterceptResult(AssetServeOutcome.IGNORED_NON_CRITICAL_MISSING, errorResponse(404, "Not Found"))
    }
  }

  private fun serveWebBundlePath(rawPath: String): WebResourceResponse? {
    val clean = rawPath.trimStart('/').ifEmpty { "index.html" }
    if (!AssetManifestVerifier.isSafeRelativePath(clean)) {
      return errorResponse(403, "Forbidden")
    }
    val stream = webBundleOpener.open(clean) ?: return null
    val mime = mimeTypeFor(clean)
    return WebResourceResponse(
      mime,
      defaultEncodingFor(mime),
      200,
      "OK",
      corsAndSecurityHeaders(),
      stream,
    )
  }

  private fun serveVerifiedGameAsset(rawRelativePath: String): InterceptResult {
    if (hasUnsafeEncodedSequence(rawRelativePath)) {
      return InterceptResult(AssetServeOutcome.BLOCKED_UNSAFE_PATH, errorResponse(403, "Forbidden"))
    }
    val decoded = runCatching { Uri.decode(rawRelativePath) }.getOrNull().orEmpty().trimStart('/')
    if (!AssetManifestVerifier.isSafeRelativePath(decoded)) {
      return InterceptResult(AssetServeOutcome.BLOCKED_UNSAFE_PATH, errorResponse(403, "Forbidden"))
    }

    val criticality = classifyAsset(decoded)
    val configErrors = config.validate(allowLoopbackHttpForTest)
    val manifest = verifiedManifest
    if (configErrors.isNotEmpty() || manifest == null) {
      val reason = "Manifest aset belum terverifikasi atau konfigurasi build masih placeholder."
      if (criticality == AssetCriticality.CRITICAL_GAMEPLAY) {
        onCriticalAssetFailure(decoded, reason)
      }
      return InterceptResult(
        AssetServeOutcome.BLOCKED_UNCONFIGURED_OR_UNVERIFIED,
        errorResponse(503, "Manifest Unverified"),
      )
    }

    val entry = manifestByPath[decoded]
    if (entry == null) {
      val reason = "Aset tidak terdaftar pada manifest terverifikasi."
      return handleMissingOrCorruptAsset(decoded, criticality, reason, statusCode = 404)
    }

    val file = assetCacheManager.openVerifiedAsset(decoded)
    if (file == null || !file.isFile) {
      val reason = "File aset tidak ditemukan di cache lokal terverifikasi."
      return handleMissingOrCorruptAsset(decoded, criticality, reason, statusCode = 404)
    }

    val actualSize = file.length()
    if (actualSize != entry.size) {
      sessionVerifiedHashes.remove(decoded)
      val reason = "Ukuran file aset tidak cocok ($actualSize != ${entry.size})."
      return handleMissingOrCorruptAsset(decoded, criticality, reason, statusCode = 500)
    }

    val fileStamp = actualSize to file.lastModified()
    if (sessionVerifiedHashes[decoded] != fileStamp) {
      val actualSha = runCatching { AssetCacheManager.sha256File(file) }.getOrNull()
      if (actualSha != entry.sha256) {
        sessionVerifiedHashes.remove(decoded)
        val reason = "Verifikasi SHA-256 aset gagal."
        return handleMissingOrCorruptAsset(decoded, criticality, reason, statusCode = 500)
      }
      sessionVerifiedHashes[decoded] = fileStamp
    }

    val mime = mimeTypeFor(decoded)
    val stream = FileInputStream(file)
    return InterceptResult(
      AssetServeOutcome.SERVED_VERIFIED_ASSET,
      WebResourceResponse(
        mime,
        defaultEncodingFor(mime),
        200,
        "OK",
        corsAndSecurityHeaders(),
        stream,
      ),
    )
  }

  private fun handleMissingOrCorruptAsset(
    relativePath: String,
    criticality: AssetCriticality,
    reason: String,
    statusCode: Int,
  ): InterceptResult {
    return if (criticality == AssetCriticality.CRITICAL_GAMEPLAY) {
      onCriticalAssetFailure(relativePath, reason)
      InterceptResult(
        AssetServeOutcome.BLOCKED_CRITICAL_FAILURE,
        errorResponse(statusCode, "Critical Asset Failure"),
      )
    } else {
      onNonCriticalWarning(relativePath, reason)
      InterceptResult(
        AssetServeOutcome.IGNORED_NON_CRITICAL_MISSING,
        errorResponse(404, "Optional Asset Unavailable"),
      )
    }
  }

  private fun corsAndSecurityHeaders(): Map<String, String> =
    mapOf(
      "Access-Control-Allow-Origin" to WebOriginPolicy.APP_ORIGIN,
      "X-Content-Type-Options" to "nosniff",
      "Cache-Control" to "no-store",
    )

  private fun errorResponse(code: Int, reason: String): WebResourceResponse =
    WebResourceResponse(
      "text/plain",
      "UTF-8",
      code,
      reason,
      mapOf("X-Content-Type-Options" to "nosniff", "Cache-Control" to "no-store"),
      ByteArrayInputStream(ByteArray(0)),
    )

  companion object {
    private const val TAG = "PblabsAssetInterceptor"
    private val UNSAFE_ENCODED_REGEX = Regex("%(00|25|2e|2f|5c)", RegexOption.IGNORE_CASE)

    fun hasUnsafeEncodedSequence(rawPath: String): Boolean = UNSAFE_ENCODED_REGEX.containsMatchIn(rawPath)

    fun classifyAsset(relativePath: String): AssetCriticality {
      val clean = relativePath.trimStart('/').lowercase()
      return when {
        clean.startsWith("maps/") -> AssetCriticality.CRITICAL_GAMEPLAY
        clean.startsWith("weapons/models/") -> AssetCriticality.CRITICAL_GAMEPLAY
        clean.startsWith("weapons/complete") -> AssetCriticality.CRITICAL_GAMEPLAY
        clean == "weapons/weapons.json" -> AssetCriticality.CRITICAL_GAMEPLAY
        clean.startsWith("weapons/anim/") && (clean.endsWith(".json") || clean.endsWith(".glb")) ->
          AssetCriticality.CRITICAL_GAMEPLAY
        clean.startsWith("objects/") && (clean.endsWith(".glb") || clean.endsWith(".json")) ->
          AssetCriticality.CRITICAL_GAMEPLAY
        clean == "equip/index.json" -> AssetCriticality.CRITICAL_GAMEPLAY
        clean.startsWith("cross/weapons/") -> AssetCriticality.CRITICAL_GAMEPLAY
        clean.startsWith("cross/maps/") -> AssetCriticality.CRITICAL_GAMEPLAY
        clean.startsWith("cross/config/") -> AssetCriticality.CRITICAL_GAMEPLAY
        clean == "ui/cross/strings.json" -> AssetCriticality.CRITICAL_GAMEPLAY
        clean.startsWith("chars/") && (clean.endsWith(".json") || clean.endsWith(".glb")) ->
          AssetCriticality.CRITICAL_GAMEPLAY
        clean.endsWith(".wasm") -> AssetCriticality.CRITICAL_GAMEPLAY
        else -> AssetCriticality.NON_CRITICAL_VISUAL
      }
    }

    fun mimeTypeFor(path: String): String {
      val lower = path.lowercase()
      return when {
        lower.endsWith(".html") -> "text/html"
        lower.endsWith(".js") || lower.endsWith(".mjs") -> "application/javascript"
        lower.endsWith(".css") -> "text/css"
        lower.endsWith(".json") || lower.endsWith(".webmanifest") -> "application/json"
        lower.endsWith(".wasm") -> "application/wasm"
        lower.endsWith(".glb") -> "model/gltf-binary"
        lower.endsWith(".gltf") -> "model/gltf+json"
        lower.endsWith(".png") -> "image/png"
        lower.endsWith(".jpg") || lower.endsWith(".jpeg") -> "image/jpeg"
        lower.endsWith(".webp") -> "image/webp"
        lower.endsWith(".svg") -> "image/svg+xml"
        lower.endsWith(".cur") || lower.endsWith(".ico") -> "image/x-icon"
        lower.endsWith(".ogg") -> "audio/ogg"
        lower.endsWith(".wav") -> "audio/wav"
        else -> "application/octet-stream"
      }
    }

    private fun defaultEncodingFor(mime: String): String? =
      if (mime.startsWith("text/") || mime == "application/javascript" || mime == "application/json") {
        "UTF-8"
      } else {
        null
      }
  }
}
