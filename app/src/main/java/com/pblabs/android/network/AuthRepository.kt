package com.pblabs.android.network

import com.pblabs.android.config.PblabsConfig
import com.pblabs.android.security.AuthSession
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

sealed class AuthResponse {
  data class Success(val session: AuthSession) : AuthResponse()
  data class Failure(val statusCode: Int, val message: String) : AuthResponse()
}

/**
 * Klien autentikasi Native terhadap endpoint backend PBLabs (/api/login dan /api/register).
 * Skema JSON terverifikasi dari server/src/web/webServer.ts & server/src/web/accounts/accounts.ts.
 */
class AuthRepository(
  private val callFactory: Call.Factory = defaultClient(),
  private val allowLoopbackHttpForTest: Boolean = false,
  private val clockMs: () -> Long = { System.currentTimeMillis() },
) {
  suspend fun login(baseUrl: String, username: String, password: String): AuthResponse {
    val body =
      JSONObject().apply {
        put("username", username.trim())
        put("password", password)
      }
    return postCredentials(baseUrl, "/api/login", body)
  }

  suspend fun register(
    baseUrl: String,
    username: String,
    password: String,
    email: String?,
  ): AuthResponse {
    val body =
      JSONObject().apply {
        put("username", username.trim())
        put("password", password)
        val cleanEmail = email?.trim().orEmpty()
        if (cleanEmail.isNotEmpty()) put("email", cleanEmail)
      }
    return postCredentials(baseUrl, "/api/register", body)
  }

  private suspend fun postCredentials(
    rawBaseUrl: String,
    path: String,
    payload: JSONObject,
  ): AuthResponse =
    withContext(Dispatchers.IO) {
      val base = rawBaseUrl.trim().trimEnd('/')
      if (!PblabsConfig.isValidBackendUrl(base, allowLoopbackHttpForTest)) {
        return@withContext AuthResponse.Failure(0, "URL server backend tidak valid atau bukan HTTPS.")
      }
      val request =
        Request.Builder()
          .url("$base$path")
          .post(payload.toString().toRequestBody(JSON_MEDIA_TYPE))
          .header("Accept", "application/json")
          .build()

      try {
        callFactory.newCall(request).execute().use { response ->
          val bodyText = response.body?.string().orEmpty()
          val json = runCatching { JSONObject(bodyText) }.getOrNull()
          if (!response.isSuccessful) {
            val msg = json?.optString("error").takeUnless { it.isNullOrBlank() }
              ?: "Permintaan autentikasi gagal (${response.code})"
            return@withContext AuthResponse.Failure(response.code, msg)
          }
          val token = json?.optString("token", "").orEmpty()
          val playerId = json?.optString("playerId", "").orEmpty()
          val nickname = json?.optString("nickname", "").orEmpty()
          if (token.isBlank() || playerId.isBlank() || nickname.isBlank()) {
            return@withContext AuthResponse.Failure(response.code, "Respons autentikasi server tidak lengkap.")
          }
          AuthResponse.Success(
            AuthSession(
              playerId = playerId,
              nickname = nickname,
              tokenBase64 = token,
              savedAtEpochMs = clockMs(),
            ),
          )
        }
      } catch (_: IOException) {
        AuthResponse.Failure(0, "Tidak dapat menghubungi server autentikasi.")
      }
    }

  companion object {
    private val JSON_MEDIA_TYPE = "application/json; charset=utf-8".toMediaType()

    fun defaultClient(): OkHttpClient =
      OkHttpClient.Builder()
        .connectTimeout(10, TimeUnit.SECONDS)
        .readTimeout(15, TimeUnit.SECONDS)
        .writeTimeout(15, TimeUnit.SECONDS)
        .build()
  }
}
