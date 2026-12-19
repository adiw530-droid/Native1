package com.pblabs.android.webview

import android.net.Uri
import android.os.SystemClock
import android.webkit.WebView
import androidx.webkit.JavaScriptReplyProxy
import androidx.webkit.WebViewCompat
import androidx.webkit.WebViewFeature
import com.pblabs.android.config.PblabsConfig
import com.pblabs.android.runtime.MonotonicDeadlineClock
import com.pblabs.android.security.AuthSession
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Job
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch
import org.json.JSONObject
import java.lang.ref.WeakReference
import java.security.SecureRandom
import java.util.concurrent.atomic.AtomicBoolean

enum class BridgePhase {
  WAITING_PROBE,
  HANDOFF_SENT,
  AUTHENTICATED,
  COMPAT_BLOCKED,
  AUTH_FAILED,
  DISPOSED,
}

data class BridgeStatus(
  val phase: BridgePhase = BridgePhase.WAITING_PROBE,
  val probeResult: WebRuntimeProbeResult? = null,
  val authenticatedPlayerId: String? = null,
  val authenticatedUsername: String? = null,
  val blockingReasons: List<String> = emptyList(),
  val errorMessage: String? = null,
)

fun interface BridgeReplySender {
  fun send(payloadJson: String)
}

/**
 * Kontroler Auth Bridge WebView berbasis WebMessageListener (tanpa @JavascriptInterface).
 * - Memvalidasi origin tepercaya (`https://app.pblabs.local`) dan frame utama (`isMainFrame`).
 * - Menunggu hasil probe WebGL2/WebAssembly/ES2022 sebelum menyerahkan token.
 * - Melakukan handoff token SATU KALI via nonce korelasi + timeout batas waktu LOGIN_ACK (op 1281 -> 1283).
 * - Tidak menyimpan token ke WebStorage/URL/log dan langsung menghapus referensi token memori setelah dikirim.
 */
class AuthBridgeController(
  private val config: PblabsConfig,
  initialSession: AuthSession,
  private val scope: CoroutineScope,
  private val onUserExit: () -> Unit,
  private val allowLoopbackHttpForTest: Boolean = false,
  private val authTimeoutMs: Long = DEFAULT_AUTH_TIMEOUT_MS,
  private val monotonicClockMs: () -> Long = { SystemClock.elapsedRealtime() },
  private val isWebMessageListenerSupported: () -> Boolean = {
    WebViewFeature.isFeatureSupported(WebViewFeature.WEB_MESSAGE_LISTENER)
  },
  private val listenerRegistrar: (WebView, WebViewCompat.WebMessageListener) -> Unit = { wv, listener ->
    WebViewCompat.addWebMessageListener(
      wv,
      WebOriginPolicy.BRIDGE_GLOBAL_NAME,
      WebOriginPolicy.ALLOWED_BRIDGE_ORIGINS,
      listener,
    )
  },
  private val listenerUnregistrar: (WebView) -> Unit = { wv ->
    WebViewCompat.removeWebMessageListener(wv, WebOriginPolicy.BRIDGE_GLOBAL_NAME)
  },
) {
  private val deadlineClock = MonotonicDeadlineClock(monotonicClockMs)
  private val _status = MutableStateFlow(BridgeStatus())
  val status: StateFlow<BridgeStatus> = _status.asStateFlow()

  private var pendingSession: AuthSession? = initialSession
  private val handoffConsumed = AtomicBoolean(false)
  private var activeNonce: String? = null
  private var authDeadline: MonotonicDeadlineClock.AnchoredDeadline? = null
  private var timeoutJob: Job? = null
  private var activeReplySender: BridgeReplySender? = null
  private var attachedWebView: WeakReference<WebView>? = null
  private var listenerRegistered = false

  fun isListenerAttached(): Boolean = listenerRegistered

  internal fun hasPendingSession(): Boolean = pendingSession != null
  internal fun hasActiveNonce(): Boolean = activeNonce != null
  internal fun hasActiveTimeoutJob(): Boolean = timeoutJob?.isActive == true

  fun attachToWebView(webView: WebView): Boolean {
    if (_status.value.phase == BridgePhase.DISPOSED) return false
    if (listenerRegistered && attachedWebView?.get() === webView) {
      return true
    }
    if (!isWebMessageListenerSupported()) {
      _status.value =
        BridgeStatus(
          phase = BridgePhase.COMPAT_BLOCKED,
          blockingReasons = listOf("WebView tidak mendukung WebMessageListener aman."),
          errorMessage = "Fitur WebMessageListener tidak tersedia.",
        )
      pendingSession = null
      return false
    }

    detach()

    val listener =
      WebViewCompat.WebMessageListener { _, message, sourceOrigin, isMainFrame, replyProxy ->
        val raw = message.data ?: return@WebMessageListener
        onIncomingWebMessage(
          rawMessage = raw,
          sourceOrigin = sourceOrigin.toString(),
          isMainFrame = isMainFrame,
          replySender = JavaScriptReplySender(replyProxy),
        )
      }

    listenerRegistrar(webView, listener)
    attachedWebView = WeakReference(webView)
    listenerRegistered = true
    return true
  }

  /**
   * Entry point yang dapat diuji langsung secara deterministik di JVM/Robolectric tanpa memerlukan Chromium IPC nyata.
   */
  fun onIncomingWebMessage(
    rawMessage: String,
    sourceOrigin: Uri,
    isMainFrame: Boolean,
    replySender: BridgeReplySender,
  ): Boolean = onIncomingWebMessage(rawMessage, sourceOrigin.toString(), isMainFrame, replySender)

  fun onIncomingWebMessage(
    rawMessage: String,
    sourceOrigin: String?,
    isMainFrame: Boolean,
    replySender: BridgeReplySender,
  ): Boolean {
    if (_status.value.phase == BridgePhase.DISPOSED) return false

    if (!WebOriginPolicy.isTrustedBridgeRequest(sourceOrigin, isMainFrame)) {
      return false
    }

    if (rawMessage.isEmpty() || rawMessage.length > MAX_MESSAGE_CHARS) {
      return false
    }

    val json = runCatching { JSONObject(rawMessage) }.getOrNull() ?: return false
    val type = json.optString("type", "")
    if (type.isBlank()) return false

    return when (type) {
      "PROBE_RESULT" -> handleProbeResult(rawMessage, replySender)
      "AUTH_RESULT" -> handleAuthResult(json)
      "USER_EXIT" -> {
        cancelPendingHandoffAndClearToken(detachListener = false)
        onUserExit()
        true
      }
      else -> false
    }
  }

  private fun handleProbeResult(rawMessage: String, replySender: BridgeReplySender): Boolean {
    if (_status.value.phase == BridgePhase.HANDOFF_SENT ||
      _status.value.phase == BridgePhase.AUTHENTICATED
    ) {
      return false
    }

    val probe =
      WebRuntimeCompatibility.parseProbeJson(rawMessage, monotonicClockMs)
        ?: run {
          failAuth("Payload probe kompatibilitas WebView tidak valid.")
          return false
        }

    val blockers = probe.blockingReasons()
    if (blockers.isNotEmpty()) {
      pendingSession = null
      _status.value =
        BridgeStatus(
          phase = BridgePhase.COMPAT_BLOCKED,
          probeResult = probe,
          blockingReasons = blockers,
          errorMessage = blockers.joinToString(" "),
        )
      return true
    }

    val wsBaseUrl = WebOriginPolicy.toBackendWebSocketUrl(config.baseUrl, allowLoopbackHttpForTest)
    if (config.validate(allowLoopbackHttpForTest).isNotEmpty() || wsBaseUrl == null) {
      pendingSession = null
      failAuth("Konfigurasi endpoint backend belum valid (fail-closed).")
      return false
    }

    if (!handoffConsumed.compareAndSet(false, true)) {
      return false
    }

    val session = pendingSession
    pendingSession = null
    if (session == null || session.tokenBase64.isBlank()) {
      failAuth("Sesi autentikasi satu kali tidak tersedia atau sudah kadaluarsa.")
      return false
    }

    val nonce = generateNonce()
    activeNonce = nonce
    activeReplySender = replySender
    authDeadline =
      deadlineClock.anchorServerDeadline(
        hostEpoch = 1L,
        serverNowEpochMs = 0L,
        serverDeadlineEpochMs = authTimeoutMs,
      )

    val handoffPayload =
      JSONObject().apply {
        put("type", "AUTH_HANDOFF")
        put("handoffNonce", nonce)
        put("username", session.nickname)
        put("tokenBase64", session.tokenBase64)
        put("wsBaseUrl", wsBaseUrl)
      }.toString()

    _status.value =
      BridgeStatus(
        phase = BridgePhase.HANDOFF_SENT,
        probeResult = probe,
      )

    replySender.send(handoffPayload)
    scheduleAuthTimeout()
    return true
  }

  private fun handleAuthResult(json: JSONObject): Boolean {
    if (_status.value.phase != BridgePhase.HANDOFF_SENT) {
      return false
    }
    val nonce = json.optString("handoffNonce", "")
    if (nonce.isBlank() || nonce != activeNonce) {
      return false
    }
    if (!json.has("ok") || !json.has("error")) {
      failAuth("Respons status LOGIN_ACK dari WebView tidak lengkap.")
      return false
    }

    timeoutJob?.cancel()
    timeoutJob = null
    activeNonce = null

    val ok = json.optBoolean("ok", false)
    val errorCode = json.optLong("error", -1L)
    val errorName = json.optString("errorName", "").trim()
    val playerId = json.optString("playerId", "").trim()
    val username = json.optString("username", "").trim()

    if (!ok || errorCode != 0L || playerId.isBlank() || playerId == "0") {
      val serverReason = json.optString("message", "").trim()
      val detail =
        when {
          serverReason.isNotEmpty() -> serverReason
          errorName.isNotEmpty() -> "Autentikasi protokol (op 1281) ditolak: $errorName ($errorCode)."
          else -> "Autentikasi protokol (op 1281) gagal ($errorCode)."
        }
      failAuth(detail)
      return true
    }

    _status.value =
      _status.value.copy(
        phase = BridgePhase.AUTHENTICATED,
        authenticatedPlayerId = playerId,
        authenticatedUsername = username.ifEmpty { null },
        errorMessage = null,
      )
    return true
  }

  fun dispatchLifecycleAction(action: String) {
    if (_status.value.phase == BridgePhase.DISPOSED) return
    val allowed = action == "pause" || action == "resume" || action == "mute" || action == "unmute"
    if (!allowed) return
    val payload =
      JSONObject().apply {
        put("type", "LIFECYCLE")
        put("action", action)
      }.toString()
    runCatching { activeReplySender?.send(payload) }
  }

  fun checkTimeout(): Boolean {
    val deadline = authDeadline
    if (_status.value.phase == BridgePhase.HANDOFF_SENT &&
      deadline != null &&
      deadlineClock.isExpired(deadline)
    ) {
      failAuth("Batas waktu autentikasi protokol backend (op 1281) terlampaui.")
      return true
    }
    return false
  }

  private fun scheduleAuthTimeout() {
    timeoutJob?.cancel()
    timeoutJob =
      scope.launch {
        delay(authTimeoutMs)
        checkTimeout()
      }
  }

  private fun failAuth(reason: String) {
    timeoutJob?.cancel()
    timeoutJob = null
    activeNonce = null
    pendingSession = null
    _status.value =
      _status.value.copy(
        phase = BridgePhase.AUTH_FAILED,
        errorMessage = reason,
      )
  }

  fun cancelPendingHandoffAndClearToken(detachListener: Boolean = true) {
    timeoutJob?.cancel()
    timeoutJob = null
    pendingSession = null
    activeNonce = null
    authDeadline = null
    if (detachListener) {
      detach()
    }
  }

  fun detach() {
    val wv = attachedWebView?.get()
    if (listenerRegistered && wv != null && isWebMessageListenerSupported()) {
      runCatching { listenerUnregistrar(wv) }
    }
    listenerRegistered = false
    attachedWebView = null
    activeReplySender = null
  }

  fun dispose() {
    cancelPendingHandoffAndClearToken(detachListener = true)
    _status.value = _status.value.copy(phase = BridgePhase.DISPOSED)
  }

  private class JavaScriptReplySender(
    private val proxy: JavaScriptReplyProxy,
  ) : BridgeReplySender {
    override fun send(payloadJson: String) {
      proxy.postMessage(payloadJson)
    }
  }

  private fun generateNonce(): String {
    val bytes = ByteArray(16)
    SECURE_RANDOM.nextBytes(bytes)
    return bytes.joinToString("") { "%02x".format(it) }
  }

  companion object {
    const val DEFAULT_AUTH_TIMEOUT_MS = 15_000L
    private const val MAX_MESSAGE_CHARS = 16_384
    private val SECURE_RANDOM = SecureRandom()
  }
}
