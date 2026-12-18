package com.pblabs.android.config

import com.pblabs.android.BuildConfig
import okhttp3.HttpUrl.Companion.toHttpUrlOrNull

/**
 * Konfigurasi eksplisit runtime PBLabs dari BuildConfig (disuntikkan via .env / .env.example).
 * Kunci publik Ed25519 di sini adalah kunci verifikasi publik (bukan kunci privat).
 */
data class PblabsConfig(
  val baseUrl: String,
  val assetManifestUrl: String,
  val manifestPublicKeyEd25519: String,
  val appVersionCode: Int,
) {
  fun validate(allowLoopbackHttpForTest: Boolean = false): List<String> {
    val errors = mutableListOf<String>()
    if (!isValidBackendUrl(baseUrl, allowLoopbackHttpForTest)) {
      errors += "PBLABS_BASE_URL harus berupa URL HTTPS yang valid (atau localhost hanya untuk uji)."
    }
    if (!isValidBackendUrl(assetManifestUrl, allowLoopbackHttpForTest)) {
      errors += "PBLABS_ASSET_MANIFEST_URL harus berupa URL HTTPS yang valid."
    }
    if (com.pblabs.android.assets.Ed25519Verifier.decodePublicKeyString(manifestPublicKeyEd25519) == null) {
      errors += "PBLABS_MANIFEST_PUBKEY_ED25519 belum dikonfigurasi dengan kunci publik Ed25519 yang valid."
    }
    return errors
  }

  companion object {
    fun fromBuildConfig(): PblabsConfig =
      PblabsConfig(
        baseUrl = BuildConfig.PBLABS_BASE_URL.trim().trimEnd('/'),
        assetManifestUrl = BuildConfig.PBLABS_ASSET_MANIFEST_URL.trim(),
        manifestPublicKeyEd25519 = BuildConfig.PBLABS_MANIFEST_PUBKEY_ED25519.trim(),
        appVersionCode = BuildConfig.VERSION_CODE,
      )

    fun isValidBackendUrl(raw: String, allowLoopbackHttpForTest: Boolean = false): Boolean {
      val parsed = raw.toHttpUrlOrNull() ?: return false
      if (parsed.scheme == "https") return true
      return allowLoopbackHttpForTest &&
        parsed.scheme == "http" &&
        (parsed.host == "127.0.0.1" || parsed.host == "localhost")
    }
  }
}
