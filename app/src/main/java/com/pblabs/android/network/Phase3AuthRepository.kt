package com.pblabs.android.network

import com.pblabs.android.config.PblabsConfig
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import okhttp3.Call
import okhttp3.MediaType.Companion.toMediaType
import okhttp3.OkHttpClient
import okhttp3.Request
import okhttp3.RequestBody.Companion.toRequestBody
import org.json.JSONObject
import java.io.IOException
import java.util.concurrent.TimeUnit

data class Phase3AuthTokens(
  val accountId: String,
  val username: String,
  val sessionId: String,
  val accessToken: String,
  val accessExpiresIn: Long,
  val refreshToken: String,
  val refreshExpiresAt: String,
  val receivedAtEpochMs: Long,
)

data class GameConnectionTicket(val value: String, val expiresInSeconds: Long)

class Phase3AuthException(
  val statusCode: Int,
  val errorCode: String,
) : IOException("Authentication request failed ($statusCode: $errorCode)")

/**
 * HTTP client for the Phase 3 identity contract. Tokens are returned to the native caller only;
 * this class never logs request bodies, bearer credentials, or response token values.
 */
class Phase3AuthRepository(
  private val callFactory: Call.Factory = defaultClient(),
  private val allowLoopbackHttpForTest: Boolean = false,
  private val clockMs: () -> Long = { System.currentTimeMillis() },
) {
  suspend fun register(
    baseUrl: String,
    username: String,
    password: String,
    deviceLabel: String? = null,
  ): Phase3AuthTokens = credentials(baseUrl, "/v1/auth/register", username, password, deviceLabel)

  suspend fun login(
    baseUrl: String,
    username: String,
    password: String,
    deviceLabel: String? = null,
  ): Phase3AuthTokens = credentials(baseUrl, "/v1/auth/login", username, password, deviceLabel)

  suspend fun refresh(baseUrl: String, refreshToken: String): Phase3AuthTokens {
    require(refreshToken.isNotBlank() && refreshToken.length <= 256) { "Invalid refresh token" }
    return post(baseUrl, "/v1/auth/refresh", JSONObject().put("refreshToken", refreshToken), null)
      .toTokens()
  }

  suspend fun logout(baseUrl: String, accessToken: String) {
    require(accessToken.isNotBlank()) { "Missing access token" }
    post(baseUrl, "/v1/auth/logout", JSONObject(), accessToken)
  }

  suspend fun requestGameTicket(baseUrl: String, accessToken: String): GameConnectionTicket {
    require(accessToken.isNotBlank()) { "Missing access token" }
    val json = post(baseUrl, "/v1/auth/game-ticket", JSONObject(), accessToken)
    val ticket = json.optString("ticket", "")
    val expiresIn = json.optLong("expiresIn", 0L)
    if (ticket.isBlank() || ticket.length > 4096 || expiresIn <= 0L) {
      throw IOException("Invalid game-ticket response")
    }
    return GameConnectionTicket(ticket, expiresIn)
  }

  private suspend fun credentials(
    baseUrl: String,
    path: String,
    username: String,
    password: String,
    deviceLabel: String?,
  ): Phase3AuthTokens {
    require(username.isNotBlank() && username.length <= 64) { "Invalid username" }
    require(password.isNotEmpty() && password.length <= 128) { "Invalid password" }
    val body = JSONObject()
      .put("username", username)
      .put("password", password)
    deviceLabel?.trim()?.takeIf { it.isNotEmpty() }?.let { body.put("deviceLabel", it.take(120)) }
    return post(baseUrl, path, body, null).toTokens()
  }

  private suspend fun post(
    rawBaseUrl: String,
    path: String,
    payload: JSONObject,
    bearerToken: String?,
  ): JSONObject = withContext(Dispatchers.IO) {
    val base = rawBaseUrl.trim().trimEnd('/')
    if (!PblabsConfig.isValidBackendUrl(base, allowLoopbackHttpForTest)) {
      throw IOException("Backend URL must use HTTPS")
    }
    val builder = Request.Builder()
      .url("$base$path")
      .post(payload.toString().toRequestBody(JSON_MEDIA_TYPE))
      .header("Accept", "application/json")
    if (bearerToken != null) builder.header("Authorization", "Bearer $bearerToken")

    try {
      callFactory.newCall(builder.build()).execute().use { response ->
        val text = response.body?.string().orEmpty()
        val json = runCatching { JSONObject(text) }.getOrNull()
        if (!response.isSuccessful) {
          val code = json?.optString("error", "request_failed")?.take(80) ?: "invalid_response"
          throw Phase3AuthException(response.code, code)
        }
        json ?: throw IOException("Invalid JSON response from authentication server")
      }
    } catch (error: Phase3AuthException) {
      throw error
    } catch (error: IOException) {
      throw error
    }
  }

  private fun JSONObject.toTokens(): Phase3AuthTokens {
    val accountId = optString("accountId", "")
    val username = optString("username", "")
    val sessionId = optString("sessionId", "")
    val accessToken = optString("accessToken", "")
    val refreshToken = optString("refreshToken", "")
    val accessExpiresIn = optLong("accessExpiresIn", 0L)
    val refreshExpiresAt = optString("refreshExpiresAt", "")
    if (
      accountId.isBlank() || username.isBlank() || sessionId.isBlank() ||
      accessToken.isBlank() || refreshToken.isBlank() || accessExpiresIn <= 0L ||
      refreshExpiresAt.isBlank()
    ) {
      throw IOException("Authentication response is incomplete")
    }
    return Phase3AuthTokens(
      accountId, username, sessionId, accessToken, accessExpiresIn,
      refreshToken, refreshExpiresAt, clockMs(),
    )
  }

  companion object {
    private val JSON_MEDIA_TYPE = "application/json; charset=utf-8".toMediaType()

    fun defaultClient(): OkHttpClient = OkHttpClient.Builder()
      .connectTimeout(10, TimeUnit.SECONDS)
      .readTimeout(15, TimeUnit.SECONDS)
      .writeTimeout(15, TimeUnit.SECONDS)
      .build()
  }
}
