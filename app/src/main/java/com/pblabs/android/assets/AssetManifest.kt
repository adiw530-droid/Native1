package com.pblabs.android.assets

import com.pblabs.android.config.PblabsConfig
import org.json.JSONArray
import org.json.JSONObject
import java.security.MessageDigest

data class AssetFileEntry(
  val path: String,
  val sha256: String,
  val size: Long,
)

data class VerifiedAssetManifest(
  val schema: Int,
  val manifestVersion: Long,
  val minAppVersionCode: Int,
  val baseUrl: String,
  val files: List<AssetFileEntry>,
)

sealed class ManifestVerificationResult {
  data class Valid(val manifest: VerifiedAssetManifest) : ManifestVerificationResult()
  data class Invalid(val reason: String) : ManifestVerificationResult()
}

/**
 * Parser dan verifikator manifest.v2.json:
 * - Payload JSON dikanonikkan terlebih dahulu (CanonicalJson.stringify).
 * - Tanda tangan Ed25519 diverifikasi sebelum file apa pun diunduh.
 * - Anti-rollback: menolak manifestVersion < lastVerifiedVersion atau minAppVersionCode > appVersionCode.
 * - Anti-traversal: menolak "..", "/", "\", segmen kosong, dan duplikasi path.
 */
object AssetManifestVerifier {
  private const val EXPECTED_SCHEMA = 2
  private val SHA256_REGEX = Regex("^[0-9a-f]{64}$")

  fun verifyAndParse(
    rawJson: String,
    publicKeyEncoded: String,
    lastVerifiedVersion: Long,
    currentAppVersionCode: Int,
    allowLoopbackHttpForTest: Boolean = false,
  ): ManifestVerificationResult {
    val pubKey32 =
      Ed25519Verifier.decodePublicKeyString(publicKeyEncoded)
        ?: return ManifestVerificationResult.Invalid("Kunci publik Ed25519 manifest tidak valid atau kosong.")

    val root =
      runCatching { JSONObject(rawJson) }.getOrNull()
        ?: return ManifestVerificationResult.Invalid("Format JSON manifest tidak valid.")

    val payload =
      root.optJSONObject("payload")
        ?: return ManifestVerificationResult.Invalid("Bagian 'payload' manifest tidak ditemukan.")

    val sigString =
      root.optString("signature", "").trim()
        .takeIf { it.isNotEmpty() }
        ?: return ManifestVerificationResult.Invalid("Tanda tangan Ed25519 manifest tidak ditemukan.")

    val sigBytes =
      Ed25519Verifier.decodeBase64Flexible(sigString)
        ?.takeIf { it.size == 64 }
        ?: return ManifestVerificationResult.Invalid("Format tanda tangan Ed25519 manifest tidak valid.")

    val canonicalBytes =
      try {
        CanonicalJson.stringify(payload).toByteArray(Charsets.UTF_8)
      } catch (e: Exception) {
        return ManifestVerificationResult.Invalid("Gagal menyusun canonical JSON manifest: ${e.message}")
      }

    if (!Ed25519Verifier.verify(pubKey32, canonicalBytes, sigBytes)) {
      return ManifestVerificationResult.Invalid("Verifikasi tanda tangan Ed25519 manifest GAGAL.")
    }

    val schema = payload.optInt("schema", -1)
    if (schema != EXPECTED_SCHEMA) {
      return ManifestVerificationResult.Invalid("Skema manifest tidak didukung: $schema")
    }

    val manifestVersion = payload.optLong("manifestVersion", -1L)
    if (manifestVersion <= 0L) {
      return ManifestVerificationResult.Invalid("manifestVersion harus bernilai positif.")
    }
    if (manifestVersion < lastVerifiedVersion) {
      return ManifestVerificationResult.Invalid(
        "Anti-rollback: versi manifest $manifestVersion lebih lama daripada versi terverifikasi $lastVerifiedVersion.",
      )
    }

    val minAppVersionCode = payload.optInt("minAppVersionCode", 1)
    if (minAppVersionCode > currentAppVersionCode) {
      return ManifestVerificationResult.Invalid(
        "Aplikasi versi $currentAppVersionCode terlalu lama; dibutuhkan minimal versi $minAppVersionCode.",
      )
    }

    val baseUrl = payload.optString("baseUrl", "").trim().trimEnd('/')
    if (!PblabsConfig.isValidBackendUrl(baseUrl, allowLoopbackHttpForTest)) {
      return ManifestVerificationResult.Invalid("baseUrl manifest bukan URL HTTPS yang valid.")
    }

    val filesJson =
      payload.optJSONArray("files")
        ?: return ManifestVerificationResult.Invalid("Daftar 'files' pada manifest tidak ditemukan.")

    val entries = parseEntries(filesJson)
      ?: return ManifestVerificationResult.Invalid("Terdapat entri file tidak aman atau korup pada manifest.")

    return ManifestVerificationResult.Valid(
      VerifiedAssetManifest(
        schema = schema,
        manifestVersion = manifestVersion,
        minAppVersionCode = minAppVersionCode,
        baseUrl = baseUrl,
        files = entries,
      ),
    )
  }

  private fun parseEntries(arr: JSONArray): List<AssetFileEntry>? {
    val out = ArrayList<AssetFileEntry>(arr.length())
    val seen = HashSet<String>(arr.length())
    for (i in 0 until arr.length()) {
      val item = arr.optJSONObject(i) ?: return null
      val path = item.optString("path", "").trim()
      val sha = item.optString("sha256", "").trim().lowercase()
      val size = item.optLong("size", -1L)
      if (!isSafeRelativePath(path) || !SHA256_REGEX.matches(sha) || size < 0L) return null
      if (!seen.add(path)) return null
      out += AssetFileEntry(path = path, sha256 = sha, size = size)
    }
    return out
  }

  fun isSafeRelativePath(path: String): Boolean {
    if (path.isEmpty() || path.startsWith("/") || path.contains('\\') || path.contains('?') || path.contains('#')) {
      return false
    }
    if (path.any { it.code < 0x20 }) return false
    val segments = path.split('/')
    return segments.none { it.isEmpty() || it == "." || it == ".." }
  }

  fun sha256Hex(bytes: ByteArray): String =
    MessageDigest.getInstance("SHA-256").digest(bytes).joinToString("") { "%02x".format(it) }
}
