package com.pblabs.android.webview

import com.pblabs.android.config.PblabsConfig
import okhttp3.OkHttpClient
import okhttp3.Request
import okhttp3.Response
import okhttp3.WebSocket
import okhttp3.WebSocketListener
import org.json.JSONObject
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicBoolean

/**
 * Phase 3 WSS admission only. After {type: admitted}, the current backend intentionally has no
 * gameplay frame protocol; this client therefore reports admission and does not send game data.
 */
class Phase3GameSocketClient(
  private val client: OkHttpClient = defaultClient(),
  private val allowLoopbackHttpForTest: Boolean = false,
) {
  interface Listener {
    fun onAdmitted()
    fun onRejected(reason: String)
    fun onClosed(code: Int, reason: String)
  }

  fun connect(baseUrl: String, oneTimeTicket: String, listener: Listener): WebSocket {
    require(oneTimeTicket.isNotBlank() && oneTimeTicket.length <= 4096) { "Invalid connection ticket" }
    val wsBase = WebOriginPolicy.toBackendWebSocketUrl(baseUrl, allowLoopbackHttpForTest)
      ?: throw IllegalArgumentException("Backend WebSocket URL is invalid")
    val request = Request.Builder()
      .url("$wsBase/v1/game")
      .header("Origin", WebOriginPolicy.APP_ORIGIN)
      .build()
    val admissionHandled = AtomicBoolean(false)

    return client.newWebSocket(request, object : WebSocketListener() {
      override fun onOpen(webSocket: WebSocket, response: Response) {
        val frame = JSONObject()
          .put("type", "authenticate")
          .put("ticket", oneTimeTicket)
          .toString()
        if (!webSocket.send(frame)) {
          if (admissionHandled.compareAndSet(false, true)) listener.onRejected("Authentication frame could not be sent")
          webSocket.cancel()
        }
      }

      override fun onMessage(webSocket: WebSocket, text: String) {
        val type = runCatching { JSONObject(text).optString("type", "") }.getOrDefault("")
        if (type == "admitted") {
          if (admissionHandled.compareAndSet(false, true)) listener.onAdmitted()
        } else if (admissionHandled.compareAndSet(false, true)) {
          listener.onRejected("Unexpected server admission response")
          webSocket.close(1008, "unexpected admission response")
        }
      }

      override fun onFailure(webSocket: WebSocket, t: Throwable, response: Response?) {
        if (admissionHandled.compareAndSet(false, true)) listener.onRejected("WebSocket connection failed")
      }

      override fun onClosed(webSocket: WebSocket, code: Int, reason: String) {
        listener.onClosed(code, reason.take(120))
      }
    })
  }

  companion object {
    private fun defaultClient(): OkHttpClient = OkHttpClient.Builder()
      .connectTimeout(10, TimeUnit.SECONDS)
      .readTimeout(0, TimeUnit.MILLISECONDS)
      .writeTimeout(15, TimeUnit.SECONDS)
      .pingInterval(15, TimeUnit.SECONDS)
      .build()
  }
}
