package com.pblabs.android

import android.content.Context
import android.net.Uri
import androidx.datastore.preferences.core.PreferenceDataStoreFactory
import androidx.test.core.app.ApplicationProvider
import com.pblabs.android.assets.AssetCacheManager
import com.pblabs.android.assets.AssetManifestVerifier
import com.pblabs.android.assets.AssetSyncResult
import com.pblabs.android.assets.CanonicalJson
import com.pblabs.android.config.PblabsConfig
import com.pblabs.android.security.AuthSession
import com.pblabs.android.security.CryptoTokenStore
import com.pblabs.android.security.SessionCipher
import com.pblabs.android.webview.AssetCriticality
import com.pblabs.android.webview.AssetServeOutcome
import com.pblabs.android.webview.AuthBridgeController
import com.pblabs.android.webview.BridgePhase
import com.pblabs.android.webview.PblabsWebViewAssetInterceptor
import com.pblabs.android.webview.WebBundleOpener
import com.pblabs.android.webview.WebRuntimeCompatibility
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.async
import kotlinx.coroutines.cancel
import kotlinx.coroutines.cancelAndJoin
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlinx.coroutines.runBlocking
import okhttp3.Call
import okhttp3.MediaType.Companion.toMediaType
import okhttp3.Protocol
import okhttp3.Request
import okhttp3.Response
import okhttp3.ResponseBody.Companion.toResponseBody
import okio.Timeout
import okio.buffer
import okio.source
import org.json.JSONArray
import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config
import java.io.ByteArrayInputStream
import java.io.File
import java.io.InputStream
import java.nio.file.Files
import java.security.KeyPair
import java.security.KeyPairGenerator
import java.security.Signature
import java.util.Base64
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicInteger

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [36])
class Phase2QualityGateTest {
  private val keyPair: KeyPair by lazy {
    KeyPairGenerator.getInstance("Ed25519").generateKeyPair()
  }

  private val pubKeyBase64: String by lazy {
    Base64.getEncoder().encodeToString(keyPair.public.encoded.takeLast(32).toByteArray())
  }

  private fun signManifest(
    version: Long,
    baseUrl: String,
    files: List<Pair<String, ByteArray>>,
  ): String {
    val filesArr = JSONArray()
    for ((path, bytes) in files) {
      filesArr.put(
        JSONObject().apply {
          put("path", path)
          put("sha256", AssetManifestVerifier.sha256Hex(bytes))
          put("size", bytes.size.toLong())
        },
      )
    }
    val payload =
      JSONObject().apply {
        put("schema", 2)
        put("manifestVersion", version)
        put("minAppVersionCode", 1)
        put("baseUrl", baseUrl)
        put("files", filesArr)
      }
    val canonical = CanonicalJson.stringify(payload).toByteArray(Charsets.UTF_8)
    val sig =
      Signature.getInstance("Ed25519").run {
        initSign(keyPair.private)
        update(canonical)
        sign()
      }
    return JSONObject().apply {
      put("payload", payload)
      put("signature", Base64.getEncoder().encodeToString(sig))
    }.toString()
  }

  private fun fakeTokenStore(dir: File): CryptoTokenStore {
    val ctx = ApplicationProvider.getApplicationContext<Context>()
    val ds =
      PreferenceDataStoreFactory.create(
        produceFile = { File(dir, "prefs_${System.nanoTime()}.preferences_pb") },
      )
    val noopCipher =
      object : SessionCipher {
        override fun encrypt(plaintext: ByteArray): ByteArray = plaintext.copyOf()
        override fun decrypt(ciphertextWithIv: ByteArray): ByteArray = ciphertextWithIv.copyOf()
      }
    checkNotNull(ctx)
    return CryptoTokenStore(ds, noopCipher)
  }

  private fun buildCall(request: Request, handler: (Request) -> Response): Call =
    object : Call {
      private var canceled = false
      override fun request(): Request = request
      override fun execute(): Response = handler(request)
      override fun enqueue(responseCallback: okhttp3.Callback) = throw UnsupportedOperationException()
      override fun cancel() { canceled = true }
      override fun isExecuted(): Boolean = true
      override fun isCanceled(): Boolean = canceled
      override fun timeout(): Timeout = Timeout.NONE
      override fun clone(): Call = buildCall(request, handler)
    }

  private fun textResponse(request: Request, code: Int, body: String): Response =
    Response.Builder()
      .request(request)
      .protocol(Protocol.HTTP_1_1)
      .code(code)
      .message(if (code == 200) "OK" else "ERR")
      .body(body.toResponseBody("application/json".toMediaType()))
      .build()

  private fun streamResponse(request: Request, code: Int, stream: InputStream, contentLength: Long): Response =
    Response.Builder()
      .request(request)
      .protocol(Protocol.HTTP_1_1)
      .code(code)
      .message("OK")
      .body(
        object : okhttp3.ResponseBody() {
          override fun contentType() = "application/octet-stream".toMediaType()
          override fun contentLength(): Long = contentLength
          override fun source(): okio.BufferedSource = stream.source().buffer()
        },
      )
      .build()

  @Test
  fun backendPassthrough_enforces_exact_hostname_port_scheme_userInfo_and_path() {
    val tmpDir = Files.createTempDirectory("pblabs_passthrough_test").toFile()
    try {
      val backendConfig =
        PblabsConfig(
          baseUrl = "https://pb.example.org:8443",
          assetManifestUrl = "https://pb.example.org:8443/assets/manifest.v2.json",
          manifestPublicKeyEd25519 = pubKeyBase64,
          appVersionCode = 1,
        )
      val interceptor =
        PblabsWebViewAssetInterceptor(
          webBundleOpener = WebBundleOpener { null },
          assetCacheManager = AssetCacheManager(tmpDir),
          verifiedManifest = null,
          config = backendConfig,
        )

      // Allowed exact match
      assertEquals(
        AssetServeOutcome.PASSTHROUGH_NETWORK,
        interceptor.interceptWithOutcome(Uri.parse("https://pb.example.org:8443/api/health")).outcome,
      )

      // Foreign hostname with the SAME port as backend must be blocked
      val blockedUris =
        listOf(
          "https://evil.example.org:8443/api/health",
          "https://pb.example.org.evil.com:8443/api/health",
          "https://sub.pb.example.org:8443/api/health",
          "https://pb.example.org.:8443/api/health",
          "http://pb.example.org:8443/api/health",
          "https://pb.example.org:443/api/health",
          "https://user:pass@pb.example.org:8443/api/health",
          "https://pb.example.org:8443/assets",
          "https://pb.example.org:8443/assets/maps/mstation/visual.glb",
          "https://pb.example.org:8443/api%2fhealth",
          "https://pb.example.org:8443/api/%252e%252e/secret",
          "https://pb.example.org:8443/api/../secret",
          "https://pb.example.org:8443/api%5chealth",
        )
      for (u in blockedUris) {
        val res = interceptor.interceptWithOutcome(Uri.parse(u))
        assertEquals("Should block $u", AssetServeOutcome.BLOCKED_UNCONFIGURED_OR_UNVERIFIED, res.outcome)
        assertEquals("Should return 403 for $u", 403, res.response?.statusCode)
      }

      // Loopback HTTP exception still rejects foreign hostname on same port
      val loopbackConfig =
        PblabsConfig(
          baseUrl = "http://127.0.0.1:8090",
          assetManifestUrl = "http://127.0.0.1:8090/assets/manifest.v2.json",
          manifestPublicKeyEd25519 = pubKeyBase64,
          appVersionCode = 1,
        )
      val loopbackInterceptor =
        PblabsWebViewAssetInterceptor(
          webBundleOpener = WebBundleOpener { null },
          assetCacheManager = AssetCacheManager(tmpDir),
          verifiedManifest = null,
          config = loopbackConfig,
          allowLoopbackHttpForTest = true,
        )
      assertEquals(
        AssetServeOutcome.PASSTHROUGH_NETWORK,
        loopbackInterceptor.interceptWithOutcome(Uri.parse("http://127.0.0.1:8090/api/health")).outcome,
      )
      assertEquals(
        AssetServeOutcome.BLOCKED_UNCONFIGURED_OR_UNVERIFIED,
        loopbackInterceptor.interceptWithOutcome(Uri.parse("http://evil.local:8090/api/health")).outcome,
      )
    } finally {
      tmpDir.deleteRecursively()
    }
  }

  @Test
  fun assetCacheManager_serializes_concurrent_syncs_and_handles_cancellation_and_failure() = runBlocking {
    val tmpDir = Files.createTempDirectory("pblabs_concurrency_test").toFile()
    try {
      val tokenStore = fakeTokenStore(tmpDir)
      val v1Bytes = "MAP_V1_DATA".toByteArray()
      val v2Bytes = "MAP_V2_DATA_UPDATED".toByteArray()
      val v1Manifest = signManifest(1L, "http://127.0.0.1:8090/assets", listOf("maps/test.glb" to v1Bytes))
      val v2Manifest = signManifest(2L, "http://127.0.0.1:8090/assets", listOf("maps/test.glb" to v2Bytes))

      val cfg =
        PblabsConfig(
          baseUrl = "http://127.0.0.1:8090",
          assetManifestUrl = "http://127.0.0.1:8090/assets/manifest.v2.json",
          manifestPublicKeyEd25519 = pubKeyBase64,
          appVersionCode = 1,
        )

      // 1) Seed valid active v1
      val seedFactory = Call.Factory { req ->
        buildCall(req) {
          when {
            req.url.encodedPath.endsWith("manifest.v2.json") -> textResponse(req, 200, v1Manifest)
            else -> streamResponse(req, 200, ByteArrayInputStream(v1Bytes), v1Bytes.size.toLong())
          }
        }
      }
      val seedMgr = AssetCacheManager(tmpDir, seedFactory, allowLoopbackHttpForTest = true, storageMarginBytes = 0L)
      val seedRes = seedMgr.syncAssets(cfg, tokenStore) {}
      assertTrue(seedRes is AssetSyncResult.Ready)
      assertEquals(v1Bytes.toList(), File(seedMgr.activeDirectory(), "maps/test.glb").readBytes().toList())

      // 2) Two concurrent syncs for v2 must never execute simultaneously (maxInFlight == 1)
      val inFlight = AtomicInteger(0)
      val maxInFlight = AtomicInteger(0)
      val concFactory = Call.Factory { req ->
        buildCall(req) {
          val cur = inFlight.incrementAndGet()
          maxInFlight.accumulateAndGet(cur, ::maxOf)
          try {
            Thread.sleep(60L)
            when {
              req.url.encodedPath.endsWith("manifest.v2.json") -> textResponse(req, 200, v2Manifest)
              else -> streamResponse(req, 200, ByteArrayInputStream(v2Bytes), v2Bytes.size.toLong())
            }
          } finally {
            inFlight.decrementAndGet()
          }
        }
      }
      val concMgr = AssetCacheManager(tmpDir, concFactory, allowLoopbackHttpForTest = true, storageMarginBytes = 0L)
      val d1 = async(Dispatchers.Default) { concMgr.syncAssets(cfg, tokenStore) {} }
      val d2 = async(Dispatchers.Default) { concMgr.syncAssets(cfg, tokenStore) {} }
      val r1 = d1.await()
      val r2 = d2.await()
      assertTrue(r1 is AssetSyncResult.Ready)
      assertTrue(r2 is AssetSyncResult.Ready)
      assertEquals("syncAssets must be serialized by Mutex", 1, maxInFlight.get())
      assertEquals(2L, concMgr.currentActiveVersion())
      assertEquals(v2Bytes.toList(), File(concMgr.activeDirectory(), "maps/test.glb").readBytes().toList())

      // 3) First sync fails -> active v2 stays intact; second sync (v3) succeeds cleanly
      val v3Bytes = "MAP_V3_OK_DATA".toByteArray()
      val v3Manifest = signManifest(3L, "http://127.0.0.1:8090/assets", listOf("maps/test.glb" to v3Bytes))
      val failFirstAttempt = AtomicInteger(0)
      val failFactory = Call.Factory { req ->
        buildCall(req) {
          when {
            req.url.encodedPath.endsWith("manifest.v2.json") -> textResponse(req, 200, v3Manifest)
            failFirstAttempt.incrementAndGet() == 1 -> textResponse(req, 500, "boom")
            else -> streamResponse(req, 200, ByteArrayInputStream(v3Bytes), v3Bytes.size.toLong())
          }
        }
      }
      val failMgr = AssetCacheManager(tmpDir, failFactory, allowLoopbackHttpForTest = true, storageMarginBytes = 0L)
      val f1 = async(Dispatchers.Default) { failMgr.syncAssets(cfg, tokenStore) {} }
      val f2 = async(Dispatchers.Default) { failMgr.syncAssets(cfg, tokenStore) {} }
      val fr1 = f1.await()
      val fr2 = f2.await()
      assertTrue(fr1 is AssetSyncResult.Failed || fr2 is AssetSyncResult.Failed)
      assertTrue(fr1 is AssetSyncResult.Ready || fr2 is AssetSyncResult.Ready)
      assertEquals(3L, failMgr.currentActiveVersion())
      assertEquals(v3Bytes.toList(), File(failMgr.activeDirectory(), "maps/test.glb").readBytes().toList())

      // 4) Cancelling active sync mid-download preserves active v3 and lets waiter finish v4 safely
      val v4Bytes = "MAP_V4_FINAL".toByteArray()
      val v4Manifest = signManifest(4L, "http://127.0.0.1:8090/assets", listOf("maps/test.glb" to v4Bytes))
      val startedDownload = CountDownLatch(1)
      val releaseDownload = CountDownLatch(1)
      val cancelAttempt = AtomicInteger(0)
      val cancelFactory = Call.Factory { req ->
        buildCall(req) {
          when {
            req.url.encodedPath.endsWith("manifest.v2.json") -> textResponse(req, 200, v4Manifest)
            cancelAttempt.incrementAndGet() == 1 -> {
              val slowStream =
                object : InputStream() {
                  private var idx = 0
                  override fun read(): Int {
                    if (idx == 0) {
                      startedDownload.countDown()
                      releaseDownload.await(2, TimeUnit.SECONDS)
                    }
                    return if (idx < v4Bytes.size) v4Bytes[idx++].toInt() and 0xFF else -1
                  }
                }
              streamResponse(req, 200, slowStream, v4Bytes.size.toLong())
            }
            else -> streamResponse(req, 200, ByteArrayInputStream(v4Bytes), v4Bytes.size.toLong())
          }
        }
      }
      val cancelMgr = AssetCacheManager(tmpDir, cancelFactory, allowLoopbackHttpForTest = true, storageMarginBytes = 0L)
      val job1 = launch(Dispatchers.Default) { cancelMgr.syncAssets(cfg, tokenStore) {} }
      assertTrue(startedDownload.await(2, TimeUnit.SECONDS))
      val job2 = async(Dispatchers.Default) { cancelMgr.syncAssets(cfg, tokenStore) {} }
      delay(40L)
      releaseDownload.countDown()
      job1.cancelAndJoin()
      val cancelWaiterResult = job2.await()
      assertTrue(cancelWaiterResult is AssetSyncResult.Ready)
      assertEquals(4L, cancelMgr.currentActiveVersion())
      assertEquals(v4Bytes.toList(), File(cancelMgr.activeDirectory(), "maps/test.glb").readBytes().toList())
      val stagingFiles = File(tmpDir, "staging").listFiles().orEmpty()
      assertTrue("Staging dir should be cleaned after swap", stagingFiles.isEmpty())
    } finally {
      tmpDir.deleteRecursively()
    }
  }

  @Test
  fun classifyAsset_marks_all_verified_gameplay_assets_critical_without_overclassifying_ui() {
    val critical =
      listOf(
        "maps/mstation/visual.glb",
        "maps/mstation/collision.glb",
        "maps/mstation/navgraph.bin",
        "weapons/models/100001.glb",
        "weapons/models/c4.glb",
        "weapons/complete-cross.json",
        "weapons/weapons.json",
        "weapons/anim/index.json",
        "weapons/anim/ak47.json",
        "objects/1001.glb",
        "objects/manifest.json",
        "equip/index.json",
        "cross/weapons/weapons.json",
        "cross/maps/bombsites.json",
        "cross/config/character.json",
        "ui/cross/strings.json",
        "chars/index.json",
        "chars/complete-cross.json",
        "chars/swat_male/ragdoll.json",
        "chars/swat_male/arms_1pv.glb",
        "physics/rapier_bg.wasm",
      )
    for (p in critical) {
      assertEquals("Expected CRITICAL_GAMEPLAY for $p", AssetCriticality.CRITICAL_GAMEPLAY, PblabsWebViewAssetInterceptor.classifyAsset(p))
    }

    val nonCritical =
      listOf(
        "ui/cross/brand/login-bg.jpg",
        "ui/cross/atlas/ingame_hud.png",
        "ui/cross/icons/index.json",
        "ui/complete-items-cross.json",
        "ui/strings/items.pt-BR.json",
        "sfx/char/UI_Button_Click_Select.wav",
        "weapons/sfx/ak47.wav",
        "weapons/fx/weaponfx.json",
        "cross/strings.json",
      )
    for (p in nonCritical) {
      assertEquals("Expected NON_CRITICAL_VISUAL for $p", AssetCriticality.NON_CRITICAL_VISUAL, PblabsWebViewAssetInterceptor.classifyAsset(p))
    }
  }

  @Test
  fun es2022_probe_failure_blocks_runtime_and_withholds_token() {
    val scope = CoroutineScope(SupervisorJob() + Dispatchers.Unconfined)
    try {
      val noEs2022 =
        """{"type":"PROBE_RESULT","webgl2Supported":true,"wasmSupported":true,"es2022Supported":false,"frontendResourcesReady":true,"rendererInfo":"Adreno","error":"Missing Array.prototype.at"}"""
      val parsed = WebRuntimeCompatibility.parseProbeJson(noEs2022)
      assertNotNull(parsed)
      assertFalse(parsed!!.isCompatible)
      assertTrue(parsed.blockingReasons().any { it.contains("ES2022") })

      val bridge =
        AuthBridgeController(
          config =
            PblabsConfig(
              baseUrl = "https://pb.example.org",
              assetManifestUrl = "https://pb.example.org/assets/manifest.v2.json",
              manifestPublicKeyEd25519 = pubKeyBase64,
              appVersionCode = 1,
            ),
          initialSession = AuthSession("99", "OldWebView", "c2VjcmV0LXRva2Vu", 1000L),
          scope = scope,
          onUserExit = {},
        )
      val replies = mutableListOf<String>()
      assertTrue(bridge.onIncomingWebMessage(noEs2022, "https://app.pblabs.local", true) { replies += it })
      assertEquals(BridgePhase.COMPAT_BLOCKED, bridge.status.value.phase)
      assertTrue("Token must not be handed off when ES2022 probe fails", replies.isEmpty())
    } finally {
      scope.cancel()
    }
  }
}
