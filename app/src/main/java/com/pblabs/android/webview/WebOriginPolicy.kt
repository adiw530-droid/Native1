package com.pblabs.android.webview

import android.net.Uri
import okhttp3.HttpUrl.Companion.toHttpUrlOrNull

/**
 * Kebijakan origin ketat untuk runtime WebView PBLabs.
 * WebView hanya diizinkan menjalankan frontend lokal pada origin HTTPS tepercaya (`https://app.pblabs.local`)
 * tanpa wildcard origin atau akses skema file/content/javascript.
 */
object WebOriginPolicy {
  const val APP_SCHEME = "https"
  const val APP_HOST = "app.pblabs.local"
  const val APP_ORIGIN = "$APP_SCHEME://$APP_HOST"
  const val ENTRYPOINT_URL = "$APP_ORIGIN/index.html"
  const val BRIDGE_GLOBAL_NAME = "__pblabsBridge"

  val ALLOWED_BRIDGE_ORIGINS: Set<String> = setOf(APP_ORIGIN)

  fun normalizeOrigin(raw: String?): String? {
    val clean = raw?.trim()?.takeIf { it.isNotEmpty() } ?: return null
    if (clean == "null" || clean == "*") return null
    val parsed = clean.toHttpUrlOrNull() ?: return null
    if (parsed.username.isNotEmpty() || parsed.password.isNotEmpty()) return null
    val defaultPort = if (parsed.scheme == "https") 443 else 80
    return if (parsed.port == defaultPort) {
      "${parsed.scheme}://${parsed.host}"
    } else {
      "${parsed.scheme}://${parsed.host}:${parsed.port}"
    }
  }

  fun isAllowedBridgeOrigin(origin: String?): Boolean {
    val normalized = normalizeOrigin(origin) ?: return false
    return normalized == APP_ORIGIN
  }

  fun isTrustedBridgeRequest(origin: String?, isMainFrame: Boolean): Boolean {
    return isMainFrame && isAllowedBridgeOrigin(origin)
  }

  fun isAppOriginUrl(url: String?): Boolean {
    val parsed = url?.toHttpUrlOrNull() ?: return false
    return parsed.username.isEmpty() && parsed.password.isEmpty() &&
      parsed.scheme == APP_SCHEME && parsed.host == APP_HOST && parsed.port == 443
  }

  fun isAllowedTopLevelNavigation(uri: Uri?): Boolean {
    if (uri == null) return false
    if (!uri.userInfo.isNullOrEmpty()) return false
    val scheme = uri.scheme?.lowercase() ?: return false
    val host = uri.host?.lowercase() ?: return false
    return scheme == APP_SCHEME && host == APP_HOST && (uri.port == -1 || uri.port == 443)
  }

  /**
   * Mengonversi PBLABS_BASE_URL (https://...) menjadi origin WebSocket aman (wss://...) untuk AuthClient/GameClient.
   * Menolak skema tidak aman atau placeholder.
   */
  fun toBackendWebSocketUrl(baseUrl: String, allowLoopbackHttpForTest: Boolean = false): String? {
    val parsed = baseUrl.trim().trimEnd('/').toHttpUrlOrNull() ?: return null
    val isPlaceholder = parsed.host == "pblabs.example.com" || parsed.host.endsWith(".example.com")
    if (isPlaceholder) return null
    val wsScheme =
      when {
        parsed.scheme == "https" -> "wss"
        allowLoopbackHttpForTest && parsed.scheme == "http" &&
          (parsed.host == "127.0.0.1" || parsed.host == "localhost") -> "ws"
        else -> return null
      }
    val defaultPort = if (parsed.scheme == "https") 443 else 80
    val portSuffix = if (parsed.port == defaultPort) "" else ":${parsed.port}"
    val path = parsed.encodedPath.trimEnd('/')
    return "$wsScheme://${parsed.host}$portSuffix$path"
  }
}
