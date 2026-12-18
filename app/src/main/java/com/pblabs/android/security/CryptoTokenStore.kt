package com.pblabs.android.security

import android.content.Context
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.Base64
import androidx.datastore.core.DataStore
import androidx.datastore.preferences.core.Preferences
import androidx.datastore.preferences.core.edit
import androidx.datastore.preferences.core.longPreferencesKey
import androidx.datastore.preferences.core.stringPreferencesKey
import androidx.datastore.preferences.preferencesDataStore
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.flow.map
import org.json.JSONObject
import java.nio.charset.StandardCharsets
import java.security.KeyStore
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

private val Context.authDataStore: DataStore<Preferences> by preferencesDataStore(name = "pblabs_auth")

data class AuthSession(
  val playerId: String,
  val nickname: String,
  val tokenBase64: String,
  val savedAtEpochMs: Long,
) {
  override fun toString(): String = "AuthSession(playerId=$playerId, nickname=$nickname, token=[REDACTED])"
}

interface SessionCipher {
  fun encrypt(plaintext: ByteArray): ByteArray
  fun decrypt(ciphertextWithIv: ByteArray): ByteArray
}

/**
 * Enkripsi AES-256-GCM berbasis AndroidKeyStore. IV acak 12-byte diletakkan di awal payload.
 */
class AndroidKeyStoreAesGcmCipher(
  private val keyAlias: String = DEFAULT_KEY_ALIAS,
) : SessionCipher {
  private fun getOrCreateKey(): SecretKey {
    val ks = KeyStore.getInstance(ANDROID_KEYSTORE).apply { load(null) }
    val existing = ks.getKey(keyAlias, null) as? SecretKey
    if (existing != null) return existing
    val generator = KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, ANDROID_KEYSTORE)
    val spec =
      KeyGenParameterSpec.Builder(
        keyAlias,
        KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT,
      )
        .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
        .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
        .setKeySize(256)
        .setRandomizedEncryptionRequired(true)
        .build()
    generator.init(spec)
    return generator.generateKey()
  }

  private fun deleteKeyEntryQuietly() {
    runCatching {
      val ks = KeyStore.getInstance(ANDROID_KEYSTORE).apply { load(null) }
      if (ks.containsAlias(keyAlias)) {
        ks.deleteEntry(keyAlias)
      }
    }
  }

  override fun encrypt(plaintext: ByteArray): ByteArray {
    return try {
      encryptOnce(plaintext)
    } catch (e: java.security.GeneralSecurityException) {
      if (e is java.security.InvalidKeyException || e is java.security.UnrecoverableKeyException) {
        deleteKeyEntryQuietly()
        encryptOnce(plaintext)
      } else {
        throw e
      }
    }
  }

  private fun encryptOnce(plaintext: ByteArray): ByteArray {
    val cipher = Cipher.getInstance(TRANSFORMATION)
    cipher.init(Cipher.ENCRYPT_MODE, getOrCreateKey())
    val iv = cipher.iv
    val encrypted = cipher.doFinal(plaintext)
    return ByteArray(1 + iv.size + encrypted.size).apply {
      this[0] = iv.size.toByte()
      System.arraycopy(iv, 0, this, 1, iv.size)
      System.arraycopy(encrypted, 0, this, 1 + iv.size, encrypted.size)
    }
  }

  override fun decrypt(ciphertextWithIv: ByteArray): ByteArray {
    require(ciphertextWithIv.size > 13) { "Payload terenkripsi tidak valid" }
    val ivLen = ciphertextWithIv[0].toInt() and 0xFF
    require(ivLen == 12 && ciphertextWithIv.size > 1 + ivLen) { "Panjang IV GCM tidak valid" }
    val iv = ciphertextWithIv.copyOfRange(1, 1 + ivLen)
    val encrypted = ciphertextWithIv.copyOfRange(1 + ivLen, ciphertextWithIv.size)
    return try {
      val cipher = Cipher.getInstance(TRANSFORMATION)
      cipher.init(Cipher.DECRYPT_MODE, getOrCreateKey(), GCMParameterSpec(128, iv))
      cipher.doFinal(encrypted)
    } catch (e: java.security.GeneralSecurityException) {
      if (e is java.security.InvalidKeyException || e is java.security.UnrecoverableKeyException) {
        deleteKeyEntryQuietly()
      }
      throw e
    }
  }

  companion object {
    private const val ANDROID_KEYSTORE = "AndroidKeyStore"
    private const val DEFAULT_KEY_ALIAS = "pblabs_session_aes256_gcm_v1"
    private const val TRANSFORMATION = "AES/GCM/NoPadding"
  }
}

/**
 * Penyimpanan sesi terenkripsi menggunakan Jetpack DataStore + AndroidKeyStore AES-GCM.
 * Tidak memakai EncryptedSharedPreferences, localStorage, URL, atau logging token.
 */
class CryptoTokenStore(
  private val dataStore: DataStore<Preferences>,
  private val cipher: SessionCipher = AndroidKeyStoreAesGcmCipher(),
) {
  constructor(context: Context, cipher: SessionCipher = AndroidKeyStoreAesGcmCipher()) : this(
    dataStore = context.applicationContext.authDataStore,
    cipher = cipher,
  )

  suspend fun saveSession(session: AuthSession) {
    val payload =
      JSONObject().apply {
        put("playerId", session.playerId)
        put("nickname", session.nickname)
        put("token", session.tokenBase64)
        put("savedAt", session.savedAtEpochMs)
      }.toString().toByteArray(StandardCharsets.UTF_8)

    val encrypted =
      try {
        cipher.encrypt(payload)
      } finally {
        payload.fill(0)
      }
    val encoded = Base64.encodeToString(encrypted, Base64.NO_WRAP)
    dataStore.edit { prefs ->
      prefs[KEY_SESSION_BLOB] = encoded
      prefs[KEY_LAST_VERIFIED_MANIFEST] = prefs[KEY_LAST_VERIFIED_MANIFEST] ?: 0L
    }
  }

  suspend fun loadSession(): AuthSession? {
    val encoded = dataStore.data.map { it[KEY_SESSION_BLOB] }.first() ?: return null
    val raw = Base64.decode(encoded, Base64.NO_WRAP)
    val plain =
      try {
        cipher.decrypt(raw)
      } catch (_: Exception) {
        clearSession()
        return null
      }
    return try {
      val json = JSONObject(String(plain, StandardCharsets.UTF_8))
      val pid = json.optString("playerId", "")
      val nick = json.optString("nickname", "")
      val token = json.optString("token", "")
      val savedAt = json.optLong("savedAt", 0L)
      if (pid.isBlank() || nick.isBlank() || token.isBlank()) null
      else AuthSession(pid, nick, token, savedAt)
    } catch (_: Exception) {
      null
    } finally {
      plain.fill(0)
    }
  }

  suspend fun clearSession() {
    dataStore.edit { prefs -> prefs.remove(KEY_SESSION_BLOB) }
  }

  suspend fun getLastVerifiedManifestVersion(): Long =
    dataStore.data.map { it[KEY_LAST_VERIFIED_MANIFEST] ?: 0L }.first()

  suspend fun setLastVerifiedManifestVersion(version: Long) {
    dataStore.edit { prefs ->
      val prev = prefs[KEY_LAST_VERIFIED_MANIFEST] ?: 0L
      if (version > prev) prefs[KEY_LAST_VERIFIED_MANIFEST] = version
    }
  }

  companion object {
    private val KEY_SESSION_BLOB = stringPreferencesKey("enc_session_blob_v1")
    private val KEY_LAST_VERIFIED_MANIFEST = longPreferencesKey("verified_manifest_version")
  }
}
