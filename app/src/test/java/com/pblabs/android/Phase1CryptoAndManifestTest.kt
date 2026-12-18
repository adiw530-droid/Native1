package com.pblabs.android

import com.pblabs.android.assets.AssetCacheManager
import com.pblabs.android.assets.AssetManifestVerifier
import com.pblabs.android.assets.AssetSyncProgress
import com.pblabs.android.assets.AssetSyncResult
import com.pblabs.android.assets.CanonicalJson
import com.pblabs.android.assets.Ed25519Verifier
import com.pblabs.android.assets.ManifestVerificationResult
import com.pblabs.android.config.PblabsConfig
import com.pblabs.android.network.AuthRepository
import com.pblabs.android.network.AuthResponse
import com.pblabs.android.runtime.AndroidThermalStatus
import com.pblabs.android.runtime.BatteryTemperatureAdvisory
import com.pblabs.android.runtime.CompatChecker
import com.pblabs.android.runtime.MonotonicDeadlineClock
import com.pblabs.android.runtime.ThermalMonitor
import com.pblabs.android.runtime.ThermalReading
import com.pblabs.android.security.CryptoTokenStore
import com.pblabs.android.security.SessionCipher
import androidx.datastore.preferences.core.PreferenceDataStoreFactory
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.runBlocking
import okhttp3.mockwebserver.Dispatcher
import okhttp3.mockwebserver.MockResponse
import okhttp3.mockwebserver.MockWebServer
import okhttp3.mockwebserver.RecordedRequest
import org.json.JSONArray
import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config
import com.pblabs.android.assets.DirectorySwapper
import java.io.File
import java.math.BigInteger
import java.nio.file.Files
import java.security.KeyPairGenerator
import java.security.Signature
import java.util.Base64
import java.util.concurrent.atomic.AtomicInteger

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [36])
class Phase1CryptoAndManifestTest {
  private fun hexToBytes(hex: String): ByteArray =
    hex.chunked(2).map { it.toInt(16).toByte() }.toByteArray()

  private fun buildSignedManifest(
    kp: java.security.KeyPair,
    manifestVersion: Long,
    minAppVersionCode: Int,
    baseUrl: String,
    entries: List<Triple<String, ByteArray, String?>>,
  ): String {
    val filesArr = JSONArray()
    for ((path, content, overrideSha) in entries) {
      filesArr.put(
        JSONObject().apply {
          put("path", path)
          put("sha256", overrideSha ?: AssetManifestVerifier.sha256Hex(content))
          put("size", content.size.toLong())
        },
      )
    }
    val payload =
      JSONObject().apply {
        put("schema", 2)
        put("manifestVersion", manifestVersion)
        put("minAppVersionCode", minAppVersionCode)
        put("baseUrl", baseUrl)
        put("files", filesArr)
      }
    val sig =
      Signature.getInstance("Ed25519").run {
        initSign(kp.private)
        update(CanonicalJson.stringify(payload).toByteArray(Charsets.UTF_8))
        Base64.getEncoder().encodeToString(sign())
      }
    return JSONObject().apply {
      put("payload", payload)
      put("signature", sig)
    }.toString()
  }

  private fun createTestTokenStore(tmpRoot: File, name: String): CryptoTokenStore {
    val dsFile = File(tmpRoot, "prefs/$name.preferences_pb").apply { parentFile?.mkdirs() }
    val ds =
      PreferenceDataStoreFactory.create(
        scope = CoroutineScope(SupervisorJob() + Dispatchers.IO),
        produceFile = { dsFile },
      )
    val passthroughCipher =
      object : SessionCipher {
        override fun encrypt(plaintext: ByteArray): ByteArray = plaintext
        override fun decrypt(ciphertextWithIv: ByteArray): ByteArray = ciphertextWithIv
      }
    return CryptoTokenStore(ds, passthroughCipher)
  }

  @Test
  fun ed25519_rfc8032_test_vectors_1_and_2() {
    // RFC 8032 Section 7.1 TEST 1 (empty message)
    val pk1 = hexToBytes("d75a980182b10ab7d54bfed3c964073a0ee172f3daa62325af021a68f707511a")
    val sig1 =
      hexToBytes(
        "e5564300c360ac729086e2cc806e828a84877f1eb8e5d974d873e06522490155" +
          "5fb8821590a33bacc61e39701cf9b46bd25bf5f0595bbe24655141438e7a100b",
      )
    assertTrue(Ed25519Verifier.verify(pk1, ByteArray(0), sig1))
    assertFalse(Ed25519Verifier.verify(pk1, byteArrayOf(0x01), sig1))

    // RFC 8032 Section 7.1 TEST 2 (message 0x72)
    val pk2 = hexToBytes("3d4017c3e843895a92b70aa74d1b7ebc9c982ccf2ec4968cc0cd55f12af4660c")
    val sig2 =
      hexToBytes(
        "92a009a9f0d4cab8720e820b5f642540a2b27b5416503f8fb3762223ebdb69da" +
          "085ac1e43e15996e458f3613d0f11d8c387b2eaeb4302aeeb00d291612bb0c00",
      )
    assertTrue(Ed25519Verifier.verify(pk2, byteArrayOf(0x72), sig2))
  }

  @Test
  fun ed25519_rejects_corrupted_signature_wrong_key_noncanonical_s_and_malformed_base64() {
    val pk1 = hexToBytes("d75a980182b10ab7d54bfed3c964073a0ee172f3daa62325af021a68f707511a")
    val pk2 = hexToBytes("3d4017c3e843895a92b70aa74d1b7ebc9c982ccf2ec4968cc0cd55f12af4660c")
    val sig1 =
      hexToBytes(
        "e5564300c360ac729086e2cc806e828a84877f1eb8e5d974d873e06522490155" +
          "5fb8821590a33bacc61e39701cf9b46bd25bf5f0595bbe24655141438e7a100b",
      )

    // RFC 8032 TEST 3 (message 0xaf82)
    val pk3 = hexToBytes("fc51cd8e6218a1a38da47ed00230f0580816ed13ba3303ac5deb911548908025")
    val sig3 =
      hexToBytes(
        "6291d657deec24024827e69c3abe01a30ce548a284743a445e3680d7db5ac3ac" +
          "18ff9b538d16f290ae67f760984dc6594a7c15e9716ed28dc027beceea1ec40a",
      )
    assertTrue(Ed25519Verifier.verify(pk3, hexToBytes("af82"), sig3))

    // Wrong key & bit-flipped signature
    assertFalse(Ed25519Verifier.verify(pk2, ByteArray(0), sig1))
    val badSig = sig1.copyOf().also { it[10] = (it[10].toInt() xor 0x01).toByte() }
    assertFalse(Ed25519Verifier.verify(pk1, ByteArray(0), badSig))

    // Exact boundary canonical scalar S == L and S >= L
    val orderLLe = hexToBytes("edd3f55c1a631258d69cf7a2def9de1400000000000000000000000000000010")
    val sigExactL = sig1.copyOfRange(0, 32) + orderLLe
    assertFalse(Ed25519Verifier.verify(pk1, ByteArray(0), sigExactL))
    val hugeSSig = sig1.copyOf().also { for (i in 32 until 64) it[i] = 0xFF.toByte() }
    assertFalse(Ed25519Verifier.verify(pk1, ByteArray(0), hugeSSig))

    // Small-order public keys & R points (order 1 identity, order 2, order 4 all-zero, order 8)
    val identityPoint = hexToBytes("0100000000000000000000000000000000000000000000000000000000000000")
    val order2Point = hexToBytes("ecffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff7f")
    val order4Point = ByteArray(32) // y=0, xSign=0 -> (+/-sqrt(-1), 0)
    val order8Point = hexToBytes("c7176a703d4dd84fba3c0b760d10670f2a2053fa2c39ccc64ec7fd7792ac037a")
    val zeroScalar = ByteArray(32)
    val forgedIdentitySig = identityPoint + zeroScalar

    assertFalse(Ed25519Verifier.isValidPublicKey(identityPoint))
    assertFalse(Ed25519Verifier.isValidPublicKey(order2Point))
    assertFalse(Ed25519Verifier.isValidPublicKey(order4Point))
    assertFalse(Ed25519Verifier.isValidPublicKey(order8Point))
    assertFalse(Ed25519Verifier.verify(identityPoint, "forged".toByteArray(), forgedIdentitySig))
    assertFalse(Ed25519Verifier.verify(order2Point, "forged".toByteArray(), forgedIdentitySig))
    assertFalse(Ed25519Verifier.verify(pk1, ByteArray(0), identityPoint + sig1.copyOfRange(32, 64)))
    assertFalse(Ed25519Verifier.verify(pk1, ByteArray(0), order8Point + sig1.copyOfRange(32, 64)))

    // Non-canonical point encodings (y == P, y > P, negative-zero xSign == 1) & wrong length
    val yEqualsP = hexToBytes("edffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff7f")
    val yGreaterP = hexToBytes("eeffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff7f")
    val negZeroIdentity = hexToBytes("0100000000000000000000000000000000000000000000000000000000000080")
    assertFalse(Ed25519Verifier.isValidPublicKey(yEqualsP))
    assertFalse(Ed25519Verifier.isValidPublicKey(yGreaterP))
    assertFalse(Ed25519Verifier.isValidPublicKey(negZeroIdentity))
    assertFalse(Ed25519Verifier.verify(yEqualsP, ByteArray(0), sig1))
    assertFalse(Ed25519Verifier.verify(pk1.copyOf(31), ByteArray(0), sig1))
    assertFalse(Ed25519Verifier.verify(pk1, ByteArray(0), sig1.copyOf(63)))

    // Malformed Base64 padding, non-zero trailing pad bits ("AB=="), and bad SPKI key
    assertNull(Ed25519Verifier.decodeBase64Flexible(""))
    assertNull(Ed25519Verifier.decodeBase64Flexible("AA==BBBB"))
    assertNull(Ed25519Verifier.decodeBase64Flexible("AB=C"))
    assertNull(Ed25519Verifier.decodeBase64Flexible("AB=="))
    assertNull(Ed25519Verifier.decodeBase64Flexible("A"))
    assertNull(Ed25519Verifier.decodePublicKeyString("UNCONFIGURED_ED25519_PUBKEY"))
    assertNull(Ed25519Verifier.decodePublicKeyString("0100000000000000000000000000000000000000000000000000000000000000"))
    val badSpki = ByteArray(44).also { it[0] = 0x30; it[1] = 0x2b }
    assertNull(Ed25519Verifier.parsePublicKey(badSpki))
  }

  @Test
  fun canonicalJson_sorts_keys_deterministically() {
    val objA =
      JSONObject().apply {
        put("z", 1)
        put("a", "hi")
        put("big", BigInteger("90071992547409931234"))
        put("negZero", -0.0)
        put("m", JSONObject().apply { put("b", true); put("a", false) })
      }
    val objB =
      JSONObject().apply {
        put("m", JSONObject().apply { put("a", false); put("b", true) })
        put("negZero", 0)
        put("big", BigInteger("90071992547409931234"))
        put("a", "hi")
        put("z", 1)
      }
    val expected = """{"a":"hi","big":90071992547409931234,"m":{"a":false,"b":true},"negZero":0,"z":1}"""
    assertEquals(expected, CanonicalJson.stringify(objA))
    assertEquals(expected, CanonicalJson.stringify(objB))
  }

  @Test
  fun manifestVerifier_accepts_signed_manifest_and_blocks_rollback_and_tampering() {
    val kpg = KeyPairGenerator.getInstance("Ed25519")
    val kp = kpg.generateKeyPair()
    val pubB64 = Base64.getEncoder().encodeToString(kp.public.encoded)

    val payload =
      JSONObject().apply {
        put("schema", 2)
        put("manifestVersion", 10L)
        put("minAppVersionCode", 2)
        put("baseUrl", "https://assets.pblabs.example.com/v10")
        put(
          "files",
          JSONArray().put(
            JSONObject().apply {
              put("path", "ui/brand.png")
              put("sha256", AssetManifestVerifier.sha256Hex("hello".toByteArray()))
              put("size", 5L)
            },
          ),
        )
      }

    val canonical = CanonicalJson.stringify(payload).toByteArray(Charsets.UTF_8)
    val sig =
      Signature.getInstance("Ed25519").run {
        initSign(kp.private)
        update(canonical)
        Base64.getEncoder().encodeToString(sign())
      }

    val signedManifest =
      JSONObject().apply {
        put("payload", payload)
        put("signature", sig)
      }.toString()

    val validRes =
      AssetManifestVerifier.verifyAndParse(
        rawJson = signedManifest,
        publicKeyEncoded = pubB64,
        lastVerifiedVersion = 9L,
        currentAppVersionCode = 2,
      )
    assertTrue(validRes is ManifestVerificationResult.Valid)

    val rollbackRes =
      AssetManifestVerifier.verifyAndParse(
        rawJson = signedManifest,
        publicKeyEncoded = pubB64,
        lastVerifiedVersion = 11L,
        currentAppVersionCode = 2,
      )
    assertTrue(rollbackRes is ManifestVerificationResult.Invalid)

    val minAppRes =
      AssetManifestVerifier.verifyAndParse(
        rawJson = signedManifest,
        publicKeyEncoded = pubB64,
        lastVerifiedVersion = 0L,
        currentAppVersionCode = 1,
      )
    assertTrue(minAppRes is ManifestVerificationResult.Invalid)

    val tamperedPayload = JSONObject(payload.toString()).apply { put("manifestVersion", 99L) }
    val tamperedManifest =
      JSONObject().apply {
        put("payload", tamperedPayload)
        put("signature", sig)
      }.toString()
    val tamperedRes =
      AssetManifestVerifier.verifyAndParse(
        rawJson = tamperedManifest,
        publicKeyEncoded = pubB64,
        lastVerifiedVersion = 0L,
        currentAppVersionCode = 2,
      )
    assertTrue(tamperedRes is ManifestVerificationResult.Invalid)
    assertFalse(AssetManifestVerifier.isSafeRelativePath("../evil.png"))
    assertFalse(AssetManifestVerifier.isSafeRelativePath("maps/a.glb?token=1"))
    assertFalse(AssetManifestVerifier.isSafeRelativePath("maps/a.glb#frag"))
  }

  @Test
  fun assetCacheManager_supports_http_range_resume_sha256_and_atomic_swap() =
    runBlocking {
      val tmpRoot = Files.createTempDirectory("pblabs_cache_test").toFile()
      val tokenStore = createTestTokenStore(tmpRoot, "auth_resume")
      val fileContent = "hello world".toByteArray(Charsets.UTF_8) // 11 bytes
      val kpg = KeyPairGenerator.getInstance("Ed25519")
      val kp = kpg.generateKeyPair()
      val pubB64 = Base64.getEncoder().encodeToString(kp.public.encoded)

      val server = MockWebServer()
      server.start()
      try {
        val baseUrl = server.url("").toString().trimEnd('/')
        val manifestJson =
          buildSignedManifest(
            kp = kp,
            manifestVersion = 5L,
            minAppVersionCode = 1,
            baseUrl = "$baseUrl/assets",
            entries = listOf(Triple("maps/sample.txt", fileContent, null)),
          )

        var capturedRangeHeader: String? = null
        server.dispatcher =
          object : Dispatcher() {
            override fun dispatch(request: RecordedRequest): MockResponse {
              return when (request.path) {
                "/manifest.v2.json" -> MockResponse().setResponseCode(200).setBody(manifestJson)
                "/assets/maps/sample.txt" -> {
                  capturedRangeHeader = request.getHeader("Range")
                  if (capturedRangeHeader == "bytes=5-") {
                    MockResponse()
                      .setResponseCode(206)
                      .addHeader("Content-Range", "bytes 5-10/11")
                      .setBody(" world")
                  } else {
                    MockResponse().setResponseCode(200).setBody("hello world")
                  }
                }
                else -> MockResponse().setResponseCode(404)
              }
            }
          }

        val cacheRoot = File(tmpRoot, "pblabs_assets")
        val partFile = File(cacheRoot, "staging/v5/maps/sample.txt.part").apply { parentFile?.mkdirs() }
        partFile.writeBytes("hello".toByteArray(Charsets.UTF_8))

        val manager = AssetCacheManager(cacheRoot, allowLoopbackHttpForTest = true)
        val cfg =
          PblabsConfig(
            baseUrl = baseUrl,
            assetManifestUrl = "$baseUrl/manifest.v2.json",
            manifestPublicKeyEd25519 = pubB64,
            appVersionCode = 1,
          )
        val events = mutableListOf<AssetSyncProgress>()
        val result = manager.syncAssets(cfg, tokenStore) { events += it }

        assertTrue(result is AssetSyncResult.Ready)
        assertEquals("bytes=5-", capturedRangeHeader)
        val verifiedFile = manager.openVerifiedAsset("maps/sample.txt")
        assertNotNull(verifiedFile)
        assertEquals("hello world", verifiedFile!!.readText())
        assertNull(manager.openVerifiedAsset("../maps/sample.txt"))
        assertEquals(5L, tokenStore.getLastVerifiedManifestVersion())
        assertEquals(100, events.last().percent)
      } finally {
        server.shutdown()
        tmpRoot.deleteRecursively()
      }
    }

  @Test
  fun assetCacheManager_rejects_bad_signature_and_manifest_rollback_before_download() =
    runBlocking {
      val tmpRoot = Files.createTempDirectory("pblabs_cache_sig_rollback").toFile()
      val tokenStore = createTestTokenStore(tmpRoot, "auth_sig_rb")
      tokenStore.setLastVerifiedManifestVersion(10L)

      val kpg = KeyPairGenerator.getInstance("Ed25519")
      val kpRight = kpg.generateKeyPair()
      val kpWrong = kpg.generateKeyPair()
      val pubRightB64 = Base64.getEncoder().encodeToString(kpRight.public.encoded)
      val payloadBytes = "asset-v11".toByteArray()

      val server = MockWebServer()
      server.start()
      val assetDownloadHits = AtomicInteger(0)
      try {
        val baseUrl = server.url("").toString().trimEnd('/')
        val manifestSignedByWrongKey =
          buildSignedManifest(
            kp = kpWrong,
            manifestVersion = 11L,
            minAppVersionCode = 1,
            baseUrl = "$baseUrl/assets",
            entries = listOf(Triple("ui/data.bin", payloadBytes, null)),
          )
        val manifestRollback =
          buildSignedManifest(
            kp = kpRight,
            manifestVersion = 9L,
            minAppVersionCode = 1,
            baseUrl = "$baseUrl/assets",
            entries = listOf(Triple("ui/data.bin", payloadBytes, null)),
          )
        var serveRollback = false
        server.dispatcher =
          object : Dispatcher() {
            override fun dispatch(request: RecordedRequest): MockResponse {
              return when {
                request.path == "/manifest.v2.json" ->
                  MockResponse().setResponseCode(200).setBody(
                    if (serveRollback) manifestRollback else manifestSignedByWrongKey,
                  )
                request.path?.startsWith("/assets/") == true -> {
                  assetDownloadHits.incrementAndGet()
                  MockResponse().setResponseCode(200).setBody("asset-v11")
                }
                else -> MockResponse().setResponseCode(404)
              }
            }
          }

        val cacheRoot = File(tmpRoot, "pblabs_assets")
        val manager = AssetCacheManager(cacheRoot, allowLoopbackHttpForTest = true)
        val cfg = PblabsConfig(baseUrl, "$baseUrl/manifest.v2.json", pubRightB64, 1)

        val badSigRes = manager.syncAssets(cfg, tokenStore) {}
        assertTrue(badSigRes is AssetSyncResult.Failed)
        assertTrue((badSigRes as AssetSyncResult.Failed).reason.contains("Ed25519"))
        assertEquals(0, assetDownloadHits.get())

        serveRollback = true
        val rollbackRes = manager.syncAssets(cfg, tokenStore) {}
        assertTrue(rollbackRes is AssetSyncResult.Failed)
        assertTrue((rollbackRes as AssetSyncResult.Failed).reason.contains("Anti-rollback"))
        assertEquals(0, assetDownloadHits.get())
        assertEquals(10L, tokenStore.getLastVerifiedManifestVersion())
      } finally {
        server.shutdown()
        tmpRoot.deleteRecursively()
      }
    }

  @Test
  fun assetCacheManager_rejects_sha256_mismatch_and_preserves_active_cache() =
    runBlocking {
      val tmpRoot = Files.createTempDirectory("pblabs_cache_sha_fail").toFile()
      val tokenStore = createTestTokenStore(tmpRoot, "auth_sha")
      val cacheRoot = File(tmpRoot, "pblabs_assets")
      val activeFile = File(cacheRoot, "active/maps/sample.txt").apply { parentFile?.mkdirs() }
      activeFile.writeText("v1-active")
      File(cacheRoot, "meta/active_version.txt").apply { parentFile?.mkdirs(); writeText("1") }

      val kpg = KeyPairGenerator.getInstance("Ed25519")
      val kp = kpg.generateKeyPair()
      val pubB64 = Base64.getEncoder().encodeToString(kp.public.encoded)
      val expectedBytes = "v2-clean-bytes".toByteArray()

      val server = MockWebServer()
      server.start()
      try {
        val baseUrl = server.url("").toString().trimEnd('/')
        val manifestJson =
          buildSignedManifest(
            kp = kp,
            manifestVersion = 2L,
            minAppVersionCode = 1,
            baseUrl = "$baseUrl/assets",
            entries = listOf(Triple("maps/sample.txt", expectedBytes, null)),
          )
        server.dispatcher =
          object : Dispatcher() {
            override fun dispatch(request: RecordedRequest): MockResponse {
              return when (request.path) {
                "/manifest.v2.json" -> MockResponse().setResponseCode(200).setBody(manifestJson)
                // Same length (14 bytes), wrong SHA-256
                "/assets/maps/sample.txt" -> MockResponse().setResponseCode(200).setBody("v2-TAMPERbytes")
                else -> MockResponse().setResponseCode(404)
              }
            }
          }

        val manager = AssetCacheManager(cacheRoot, allowLoopbackHttpForTest = true)
        val cfg = PblabsConfig(baseUrl, "$baseUrl/manifest.v2.json", pubB64, 1)
        val res = manager.syncAssets(cfg, tokenStore) {}

        assertTrue(res is AssetSyncResult.Failed)
        assertTrue((res as AssetSyncResult.Failed).reason.contains("SHA-256"))
        assertFalse(File(cacheRoot, "staging/v2/maps/sample.txt.part").exists())
        assertEquals(1L, manager.currentActiveVersion())
        assertEquals("v1-active", manager.openVerifiedAsset("maps/sample.txt")?.readText())
      } finally {
        server.shutdown()
        tmpRoot.deleteRecursively()
      }
    }

  @Test
  fun assetCacheManager_rejects_invalid_content_range_on_206() =
    runBlocking {
      val tmpRoot = Files.createTempDirectory("pblabs_cache_bad_cr").toFile()
      val tokenStore = createTestTokenStore(tmpRoot, "auth_cr")
      val cacheRoot = File(tmpRoot, "pblabs_assets")
      val partFile = File(cacheRoot, "staging/v3/maps/sample.txt.part").apply { parentFile?.mkdirs() }
      partFile.writeBytes("hello".toByteArray(Charsets.UTF_8))

      val kpg = KeyPairGenerator.getInstance("Ed25519")
      val kp = kpg.generateKeyPair()
      val pubB64 = Base64.getEncoder().encodeToString(kp.public.encoded)
      val fileContent = "hello world".toByteArray(Charsets.UTF_8)

      val server = MockWebServer()
      server.start()
      try {
        val baseUrl = server.url("").toString().trimEnd('/')
        val manifestJson =
          buildSignedManifest(
            kp = kp,
            manifestVersion = 3L,
            minAppVersionCode = 1,
            baseUrl = "$baseUrl/assets",
            entries = listOf(Triple("maps/sample.txt", fileContent, null)),
          )
        server.dispatcher =
          object : Dispatcher() {
            override fun dispatch(request: RecordedRequest): MockResponse {
              return when (request.path) {
                "/manifest.v2.json" -> MockResponse().setResponseCode(200).setBody(manifestJson)
                "/assets/maps/sample.txt" ->
                  // Server returns wrong start byte (4 instead of 5)
                  MockResponse()
                    .setResponseCode(206)
                    .addHeader("Content-Range", "bytes 4-10/11")
                    .setBody("o world")
                else -> MockResponse().setResponseCode(404)
              }
            }
          }

        val manager = AssetCacheManager(cacheRoot, allowLoopbackHttpForTest = true)
        val cfg = PblabsConfig(baseUrl, "$baseUrl/manifest.v2.json", pubB64, 1)
        val res = manager.syncAssets(cfg, tokenStore) {}

        assertTrue(res is AssetSyncResult.Failed)
        assertTrue((res as AssetSyncResult.Failed).reason.contains("Content-Range"))
        assertEquals(0L, manager.currentActiveVersion())
      } finally {
        server.shutdown()
        tmpRoot.deleteRecursively()
      }
    }

  @Test
  fun assetCacheManager_handles_incomplete_server_response_and_resumes_on_retry() =
    runBlocking {
      val tmpRoot = Files.createTempDirectory("pblabs_cache_trunc").toFile()
      val tokenStore = createTestTokenStore(tmpRoot, "auth_trunc")
      val cacheRoot = File(tmpRoot, "pblabs_assets")

      val kpg = KeyPairGenerator.getInstance("Ed25519")
      val kp = kpg.generateKeyPair()
      val pubB64 = Base64.getEncoder().encodeToString(kp.public.encoded)
      val fileContent = "hello world".toByteArray(Charsets.UTF_8)

      val server = MockWebServer()
      server.start()
      val attempt = AtomicInteger(0)
      try {
        val baseUrl = server.url("").toString().trimEnd('/')
        val manifestJson =
          buildSignedManifest(
            kp = kp,
            manifestVersion = 4L,
            minAppVersionCode = 1,
            baseUrl = "$baseUrl/assets",
            entries = listOf(Triple("maps/sample.txt", fileContent, null)),
          )
        server.dispatcher =
          object : Dispatcher() {
            override fun dispatch(request: RecordedRequest): MockResponse {
              return when (request.path) {
                "/manifest.v2.json" -> MockResponse().setResponseCode(200).setBody(manifestJson)
                "/assets/maps/sample.txt" -> {
                  val n = attempt.incrementAndGet()
                  if (n == 1) {
                    // Truncated 200 response: sends only first 5 bytes of 11
                    MockResponse().setResponseCode(200).setBody("hello")
                  } else {
                    assertEquals("bytes=5-", request.getHeader("Range"))
                    MockResponse()
                      .setResponseCode(206)
                      .addHeader("Content-Range", "bytes 5-10/11")
                      .setBody(" world")
                  }
                }
                else -> MockResponse().setResponseCode(404)
              }
            }
          }

        val manager = AssetCacheManager(cacheRoot, allowLoopbackHttpForTest = true)
        val cfg = PblabsConfig(baseUrl, "$baseUrl/manifest.v2.json", pubB64, 1)

        val firstRes = manager.syncAssets(cfg, tokenStore) {}
        assertTrue(firstRes is AssetSyncResult.Failed)
        assertTrue((firstRes as AssetSyncResult.Failed).reason.contains("tidak lengkap"))
        // Partial file must be retained for Range resume
        val partFile = File(cacheRoot, "staging/v4/maps/sample.txt.part")
        assertTrue(partFile.isFile)
        assertEquals(5L, partFile.length())

        // Retry completes seamlessly via Range 206
        val secondRes = manager.syncAssets(cfg, tokenStore) {}
        assertTrue(secondRes is AssetSyncResult.Ready)
        assertEquals("hello world", manager.openVerifiedAsset("maps/sample.txt")?.readText())
      } finally {
        server.shutdown()
        tmpRoot.deleteRecursively()
      }
    }

  @Test
  fun assetCacheManager_rejects_insufficient_storage_before_download() =
    runBlocking {
      val tmpRoot = Files.createTempDirectory("pblabs_cache_nospace").toFile()
      val tokenStore = createTestTokenStore(tmpRoot, "auth_nospace")
      val cacheRoot = File(tmpRoot, "pblabs_assets")
      val activeFile = File(cacheRoot, "active/maps/sample.txt").apply { parentFile?.mkdirs() }
      activeFile.writeText("v1-ok")
      File(cacheRoot, "meta/active_version.txt").apply { parentFile?.mkdirs(); writeText("1") }

      val kpg = KeyPairGenerator.getInstance("Ed25519")
      val kp = kpg.generateKeyPair()
      val pubB64 = Base64.getEncoder().encodeToString(kp.public.encoded)
      val payloadBytes = ByteArray(4096) { 0x41 }

      val server = MockWebServer()
      server.start()
      val assetHits = AtomicInteger(0)
      try {
        val baseUrl = server.url("").toString().trimEnd('/')
        val manifestJson =
          buildSignedManifest(
            kp = kp,
            manifestVersion = 2L,
            minAppVersionCode = 1,
            baseUrl = "$baseUrl/assets",
            entries = listOf(Triple("maps/large.bin", payloadBytes, null)),
          )
        server.dispatcher =
          object : Dispatcher() {
            override fun dispatch(request: RecordedRequest): MockResponse {
              return when {
                request.path == "/manifest.v2.json" -> MockResponse().setResponseCode(200).setBody(manifestJson)
                request.path?.startsWith("/assets/") == true -> {
                  assetHits.incrementAndGet()
                  MockResponse().setResponseCode(200).setBody("never")
                }
                else -> MockResponse().setResponseCode(404)
              }
            }
          }

        val manager =
          AssetCacheManager(
            rootDir = cacheRoot,
            allowLoopbackHttpForTest = true,
            usableSpaceProvider = { 512L },
            storageMarginBytes = 256L,
          )
        val cfg = PblabsConfig(baseUrl, "$baseUrl/manifest.v2.json", pubB64, 1)
        val res = manager.syncAssets(cfg, tokenStore) {}

        assertTrue(res is AssetSyncResult.Failed)
        assertTrue((res as AssetSyncResult.Failed).reason.contains("Penyimpanan perangkat tidak mencukupi"))
        assertEquals(0, assetHits.get())
        assertEquals(1L, manager.currentActiveVersion())
        assertEquals("v1-ok", manager.openVerifiedAsset("maps/sample.txt")?.readText())
      } finally {
        server.shutdown()
        tmpRoot.deleteRecursively()
      }
    }

  @Test
  fun assetCacheManager_restores_previous_active_version_when_atomic_swap_fails() =
    runBlocking {
      val tmpRoot = Files.createTempDirectory("pblabs_cache_swap_fail").toFile()
      val tokenStore = createTestTokenStore(tmpRoot, "auth_swap")
      tokenStore.setLastVerifiedManifestVersion(1L)
      val cacheRoot = File(tmpRoot, "pblabs_assets")
      val activeFile = File(cacheRoot, "active/maps/sample.txt").apply { parentFile?.mkdirs() }
      activeFile.writeText("v1-stable")
      File(cacheRoot, "meta/active_version.txt").apply { parentFile?.mkdirs(); writeText("1") }

      val kpg = KeyPairGenerator.getInstance("Ed25519")
      val kp = kpg.generateKeyPair()
      val pubB64 = Base64.getEncoder().encodeToString(kp.public.encoded)
      val v2Bytes = "v2-staged".toByteArray(Charsets.UTF_8)

      val server = MockWebServer()
      server.start()
      try {
        val baseUrl = server.url("").toString().trimEnd('/')
        val manifestJson =
          buildSignedManifest(
            kp = kp,
            manifestVersion = 2L,
            minAppVersionCode = 1,
            baseUrl = "$baseUrl/assets",
            entries = listOf(Triple("maps/sample.txt", v2Bytes, null)),
          )
        server.dispatcher =
          object : Dispatcher() {
            override fun dispatch(request: RecordedRequest): MockResponse {
              return when (request.path) {
                "/manifest.v2.json" -> MockResponse().setResponseCode(200).setBody(manifestJson)
                "/assets/maps/sample.txt" -> MockResponse().setResponseCode(200).setBody("v2-staged")
                else -> MockResponse().setResponseCode(404)
              }
            }
          }

        // Simulate failure when promoting staging/v2 -> active, forcing rollback of active_old -> active
        val failingSwapper =
          DirectorySwapper { src, dst ->
            if (src.name == "v2" && dst.name == "active") {
              false
            } else {
              src.renameTo(dst)
            }
          }
        val manager =
          AssetCacheManager(
            rootDir = cacheRoot,
            allowLoopbackHttpForTest = true,
            directorySwapper = failingSwapper,
          )
        val cfg = PblabsConfig(baseUrl, "$baseUrl/manifest.v2.json", pubB64, 1)
        val res = manager.syncAssets(cfg, tokenStore) {}

        assertTrue(res is AssetSyncResult.Failed)
        assertTrue((res as AssetSyncResult.Failed).reason.contains("versi aktif sebelumnya dipertahankan"))
        assertEquals(1L, manager.currentActiveVersion())
        assertEquals(1L, tokenStore.getLastVerifiedManifestVersion())
        assertEquals("v1-stable", manager.openVerifiedAsset("maps/sample.txt")?.readText())
      } finally {
        server.shutdown()
        tmpRoot.deleteRecursively()
      }
    }

  @Test
  fun authRepository_login_and_error_handling_with_mock_server() =
    runBlocking {
      val server = MockWebServer()
      server.start()
      try {
        server.enqueue(
          MockResponse()
            .setResponseCode(200)
            .setBody("""{"token":"dGVzdFRva2VuMTIzNDU2","playerId":"42","nickname":"Trooper"}"""),
        )
        server.enqueue(
          MockResponse()
            .setResponseCode(401)
            .setBody("""{"error":"invalid username or password"}"""),
        )
        val repo = AuthRepository(allowLoopbackHttpForTest = true, clockMs = { 123456L })
        val baseUrl = server.url("").toString().trimEnd('/')

        val ok = repo.login(baseUrl, "trooper", "secret")
        assertTrue(ok is AuthResponse.Success)
        val session = (ok as AuthResponse.Success).session
        assertEquals("42", session.playerId)
        assertEquals("Trooper", session.nickname)
        assertEquals("dGVzdFRva2VuMTIzNDU2", session.tokenBase64)

        val fail = repo.login(baseUrl, "trooper", "wrong")
        assertTrue(fail is AuthResponse.Failure)
        assertEquals(401, (fail as AuthResponse.Failure).statusCode)
        assertEquals("invalid username or password", fail.message)

        val clearHttpReject = repo.login("http://insecure.example.com", "a", "b")
        assertTrue(clearHttpReject is AuthResponse.Failure)
      } finally {
        server.shutdown()
      }
    }

  @Test
  fun thermalMonitor_maps_exact_api29_codes_and_separates_legacy_api24() {
    for (expected in AndroidThermalStatus.entries) {
      val monitor =
        ThermalMonitor(
          sdkIntProvider = { 29 },
          platformThermalStatusCodeProvider = { expected.code },
          batteryTempTenthsCProvider = { 365 },
        )
      val reading = monitor.read()
      assertTrue(reading is ThermalReading.PlatformThermalStatus)
      assertEquals(expected, (reading as ThermalReading.PlatformThermalStatus).status)
    }

    val legacyMonitor =
      ThermalMonitor(
        sdkIntProvider = { 26 },
        platformThermalStatusCodeProvider = { 4 },
        batteryTempTenthsCProvider = { 440 },
      )
    val legacyReading = legacyMonitor.read()
    assertTrue(legacyReading is ThermalReading.LegacyBatteryAdvisory)
    val advisory = legacyReading as ThermalReading.LegacyBatteryAdvisory
    assertEquals(44.0f, advisory.batteryTempCelsius)
    assertEquals(BatteryTemperatureAdvisory.HOT, advisory.advisory)
  }

  @Test
  fun monotonicDeadlineClock_uses_elapsedRealtime_delta_and_fences_hostEpoch() {
    var nowMono = 10_000L
    val clock = MonotonicDeadlineClock(monotonicClockMs = { nowMono })

    assertTrue(clock.advanceEpoch(1L))
    assertFalse(clock.advanceEpoch(1L))
    assertTrue(clock.isCommandEpochValid(1L))
    assertFalse(clock.isCommandEpochValid(2L))

    // Server wall-clock jauh berbeda dari monotonic lokal, namun TTL = 2000ms tetap konsisten.
    val deadline =
      clock.anchorServerDeadline(
        hostEpoch = 1L,
        serverNowEpochMs = 1_760_000_000_000L,
        serverDeadlineEpochMs = 1_760_000_002_000L,
      )
    assertEquals(12_000L, deadline.localMonotonicDeadlineMs)
    assertFalse(clock.isExpired(deadline))

    nowMono = 12_000L
    assertTrue(clock.isExpired(deadline))

    clock.advanceEpoch(2L)
    assertFalse(clock.isCommandEpochValid(1L))
    assertTrue(clock.isCommandEpochValid(2L))
  }

  @Test
  fun compatChecker_evaluates_chromium_baseline_and_blockers() {
    val ok = CompatChecker.evaluate("com.google.android.webview", "124.0.6367.82", true, true)
    assertTrue(ok.isReadyForNativeShell)
    assertEquals(124, ok.chromiumMajorVersion)

    val old = CompatChecker.evaluate("com.android.webview", "89.0.4389.105", true, false)
    assertFalse(old.isReadyForNativeShell)
    assertFalse(old.es2022Supported)

    val noListener = CompatChecker.evaluate("com.google.android.webview", "125.0.0.0", false, false)
    assertFalse(noListener.isReadyForNativeShell)
  }
}
