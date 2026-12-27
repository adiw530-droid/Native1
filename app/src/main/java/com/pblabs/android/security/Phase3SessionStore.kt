package com.pblabs.android.security

import android.content.Context
import android.util.Base64
import androidx.datastore.core.DataStore
import androidx.datastore.preferences.core.Preferences
import androidx.datastore.preferences.core.edit
import androidx.datastore.preferences.core.stringPreferencesKey
import androidx.datastore.preferences.preferencesDataStore
import com.pblabs.android.network.Phase3AuthTokens
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.flow.map
import org.json.JSONObject
import java.nio.charset.StandardCharsets

private val Context.phase3AuthDataStore: DataStore<Preferences> by
  preferencesDataStore(name = "pblabs_phase3_auth")

/**
 * Independent encrypted store for Phase 3 refresh/access credentials. It deliberately does not
 * alter the legacy WebView token store or hand the refresh token to JavaScript.
 */
class Phase3SessionStore(
  private val dataStore: DataStore<Preferences>,
  private val cipher: SessionCipher = AndroidKeyStoreAesGcmCipher("pblabs_phase3_session_aes256_gcm_v1"),
) {
  constructor(
    context: Context,
    cipher: SessionCipher = AndroidKeyStoreAesGcmCipher("pblabs_phase3_session_aes256_gcm_v1"),
  ) : this(context.applicationContext.phase3AuthDataStore, cipher)

  suspend fun save(tokens: Phase3AuthTokens) {
    val plaintext = JSONObject().apply {
      put("accountId", tokens.accountId)
      put("username", tokens.username)
      put("sessionId", tokens.sessionId)
      put("accessToken", tokens.accessToken)
      put("accessExpiresIn", tokens.accessExpiresIn)
      put("refreshToken", tokens.refreshToken)
      put("refreshExpiresAt", tokens.refreshExpiresAt)
      put("receivedAtEpochMs", tokens.receivedAtEpochMs)
    }.toString().toByteArray(StandardCharsets.UTF_8)

    val encrypted = try {
      cipher.encrypt(plaintext)
    } finally {
      plaintext.fill(0)
    }
    try {
      val encoded = Base64.encodeToString(encrypted, Base64.NO_WRAP)
      dataStore.edit { it[SESSION_BLOB] = encoded }
    } finally {
      encrypted.fill(0)
    }
  }

  suspend fun load(): Phase3AuthTokens? {
    val encoded = dataStore.data.map { it[SESSION_BLOB] }.first() ?: return null
    val encrypted = try {
      Base64.decode(encoded, Base64.NO_WRAP)
    } catch (_: IllegalArgumentException) {
      clear()
      return null
    }
    val plaintext = try {
      cipher.decrypt(encrypted)
    } catch (_: Exception) {
      clear()
      return null
    } finally {
      encrypted.fill(0)
    }
    return try {
      val json = JSONObject(String(plaintext, StandardCharsets.UTF_8))
      val tokens = Phase3AuthTokens(
        accountId = json.optString("accountId", ""),
        username = json.optString("username", ""),
        sessionId = json.optString("sessionId", ""),
        accessToken = json.optString("accessToken", ""),
        accessExpiresIn = json.optLong("accessExpiresIn", 0L),
        refreshToken = json.optString("refreshToken", ""),
        refreshExpiresAt = json.optString("refreshExpiresAt", ""),
        receivedAtEpochMs = json.optLong("receivedAtEpochMs", 0L),
      )
      if (
        tokens.accountId.isBlank() || tokens.username.isBlank() || tokens.sessionId.isBlank() ||
        tokens.accessToken.isBlank() || tokens.refreshToken.isBlank() ||
        tokens.accessExpiresIn <= 0L || tokens.refreshExpiresAt.isBlank()
      ) {
        clear()
        null
      } else tokens
    } catch (_: Exception) {
      clear()
      null
    } finally {
      plaintext.fill(0)
    }
  }

  suspend fun clear() {
    dataStore.edit { it.remove(SESSION_BLOB) }
  }

  companion object {
    private val SESSION_BLOB = stringPreferencesKey("enc_phase3_session_blob_v1")
  }
}
