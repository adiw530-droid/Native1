package com.pblabs.android

import android.content.Context
import android.net.Uri
import android.webkit.WebSettings
import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.test.core.app.ApplicationProvider
import com.pblabs.android.assets.AssetCacheManager
import com.pblabs.android.assets.AssetFileEntry
import com.pblabs.android.assets.AssetManifestVerifier
import com.pblabs.android.assets.VerifiedAssetManifest
import com.pblabs.android.config.PblabsConfig
import com.pblabs.android.security.AuthSession
import com.pblabs.android.ui.screens.GameWebViewScreen
import com.pblabs.android.ui.theme.PBLabsTheme
import com.pblabs.android.webview.AssetCriticality
import com.pblabs.android.webview.AssetServeOutcome
import com.pblabs.android.webview.AuthBridgeController
import com.pblabs.android.webview.BridgePhase
import com.pblabs.android.webview.BridgeReplySender
import com.pblabs.android.webview.PblabsWebViewAssetInterceptor
import com.pblabs.android.webview.PblabsWebViewHost
import com.pblabs.android.webview.WebBundleOpener
import com.pblabs.android.webview.WebOriginPolicy
import com.pblabs.android.webview.WebRuntimeCompatibility
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertSame
import org.junit.Assert.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config
import java.io.ByteArrayInputStream
import java.io.File
import java.nio.file.Files

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [36])
class Phase2WebViewSecurityTest {
  @get:Rule
  val composeRule = createComposeRule()

  private val validPubKeyBase64: String by lazy {
    val kp = java.security.KeyPairGenerator.getInstance("Ed25519").generateKeyPair()
    val raw32 = kp.public.encoded.takeLast(32).toByteArray()
    java.util.Base64.getEncoder().encodeToString(raw32)
  }

  private fun validConfig(baseUrl: String = "https://pb.example.org"): PblabsConfig =
    PblabsConfig(
      baseUrl = baseUrl,
      assetManifestUrl = "$baseUrl/assets/manifest.v2.json",
      manifestPublicKeyEd25519 = validPubKeyBase64,
      appVersionCode = 1,
    )

  private fun okProbeJson(): String =
    """{"type":"PROBE_RESULT","webgl2Supported":true,"wasmSupported":true,"es2022Supported":true,"frontendResourcesReady":true,"rendererInfo":"Adreno 740","error":null}"""

  @Test
  fun origin_policy_validates_strict_https_origin_and_rejects_untrusted_variants() {
    assertTrue(WebOriginPolicy.isAllowedBridgeOrigin("https://app.pblabs.local"))
    assertTrue(WebOriginPolicy.isAllowedBridgeOrigin("https://app.pblabs.local:443"))
    assertTrue(WebOriginPolicy.isTrustedBridgeRequest("https://app.pblabs.local", isMainFrame = true))

    assertFalse(WebOriginPolicy.isTrustedBridgeRequest("https://app.pblabs.local", isMainFrame = false))
    assertFalse(WebOriginPolicy.isAllowedBridgeOrigin("http://app.pblabs.local"))
    assertFalse(WebOriginPolicy.isAllowedBridgeOrigin("https://evil.app.pblabs.local"))
    assertFalse(WebOriginPolicy.isAllowedBridgeOrigin("https://evil.example"))
    assertFalse(WebOriginPolicy.isAllowedBridgeOrigin("*"))
    assertFalse(WebOriginPolicy.isAllowedBridgeOrigin("null"))
    assertFalse(WebOriginPolicy.isAllowedBridgeOrigin(null))
    assertFalse(WebOriginPolicy.isAllowedBridgeOrigin("https://user:pass@app.pblabs.local"))
    assertFalse(WebOriginPolicy.isAllowedTopLevelNavigation(Uri.parse("https://user:pass@app.pblabs.local/index.html")))

    assertEquals("wss://pb.example.org", WebOriginPolicy.toBackendWebSocketUrl("https://pb.example.org/"))
    assertNull(WebOriginPolicy.toBackendWebSocketUrl("https://pblabs.example.com"))
    assertNull(WebOriginPolicy.toBackendWebSocketUrl("http://pb.example.org"))
  }

  @Test
  fun authBridge_rejects_unknown_origin_and_iframe_without_exposing_token() {
    val scope = CoroutineScope(SupervisorJob() + Dispatchers.Unconfined)
    try {
      val bridge =
        AuthBridgeController(
          config = validConfig(),
          initialSession = AuthSession("42", "TacticalUser", "c2VjcmV0LXRva2Vu", 1000L),
          scope = scope,
          onUserExit = {},
        )
      val replies = mutableListOf<String>()
      val sender = BridgeReplySender { replies += it }

      assertFalse(bridge.onIncomingWebMessage(okProbeJson(), "https://attacker.example", true, sender))
      assertFalse(bridge.onIncomingWebMessage(okProbeJson(), "https://app.pblabs.local", false, sender))
      assertTrue(replies.isEmpty())
      assertEquals(BridgePhase.WAITING_PROBE, bridge.status.value.phase)
    } finally {
      scope.cancel()
    }
  }

  @Test
  fun authBridge_enforces_one_shot_token_handoff_and_validates_op1281_ack_and_timeout() {
    var fakeElapsed = 10_000L
    val fakeClock: () -> Long = { fakeElapsed }
    val scope = CoroutineScope(SupervisorJob() + Dispatchers.Unconfined)
    try {
      val bridge =
        AuthBridgeController(
          config = validConfig(),
          initialSession = AuthSession("777", "ViperPB", "dG9rZW4tMTI4MQ==", 1000L),
          scope = scope,
          onUserExit = {},
          authTimeoutMs = 15_000L,
          monotonicClockMs = fakeClock,
        )
      val replies = mutableListOf<String>()
      val sender = BridgeReplySender { replies += it }

      // Valid probe triggers exactly one AUTH_HANDOFF
      assertTrue(bridge.onIncomingWebMessage(okProbeJson(), "https://app.pblabs.local", true, sender))
      assertEquals(1, replies.size)
      assertEquals(BridgePhase.HANDOFF_SENT, bridge.status.value.phase)

      val handoff = JSONObject(replies.first())
      assertEquals("AUTH_HANDOFF", handoff.getString("type"))
      assertEquals("ViperPB", handoff.getString("username"))
      assertEquals("dG9rZW4tMTI4MQ==", handoff.getString("tokenBase64"))
      assertEquals("wss://pb.example.org", handoff.getString("wsBaseUrl"))
      val nonce = handoff.getString("handoffNonce")
      assertTrue(nonce.length >= 16)

      // Replay / duplicate probe cannot obtain the token a second time
      assertFalse(bridge.onIncomingWebMessage(okProbeJson(), "https://app.pblabs.local", true, sender))
      assertEquals(1, replies.size)

      // Mismatched nonce is rejected
      val badNonceAck = """{"type":"AUTH_RESULT","handoffNonce":"wrong-nonce","ok":true,"error":0,"errorName":"OK","playerId":"777","username":"ViperPB"}"""
      assertFalse(bridge.onIncomingWebMessage(badNonceAck, "https://app.pblabs.local", true, sender))
      assertEquals(BridgePhase.HANDOFF_SENT, bridge.status.value.phase)

      // Matching nonce with Op 1281 LOGIN_ACK success moves to AUTHENTICATED
      val okAck = """{"type":"AUTH_RESULT","handoffNonce":"$nonce","ok":true,"error":0,"errorName":"OK","playerId":"777","username":"ViperPB"}"""
      assertTrue(bridge.onIncomingWebMessage(okAck, "https://app.pblabs.local", true, sender))
      assertEquals(BridgePhase.AUTHENTICATED, bridge.status.value.phase)
      assertEquals("777", bridge.status.value.authenticatedPlayerId)

      // Separate bridge instance verifies Op 1281 failure & timeout
      val bridgeFail =
        AuthBridgeController(
          config = validConfig(),
          initialSession = AuthSession("888", "Nova", "dG9rZW4tZmFpbA==", 1000L),
          scope = scope,
          onUserExit = {},
          authTimeoutMs = 15_000L,
          monotonicClockMs = fakeClock,
        )
      val failReplies = mutableListOf<String>()
      assertTrue(bridgeFail.onIncomingWebMessage(okProbeJson(), "https://app.pblabs.local", true) { failReplies += it })
      val failNonce = JSONObject(failReplies.first()).getString("handoffNonce")
      val refusedAck = """{"type":"AUTH_RESULT","handoffNonce":"$failNonce","ok":false,"error":2147483904,"errorName":"EVENT_ERROR_LOGIN_BREAK_SESSION","playerId":"0","username":""}"""
      assertTrue(bridgeFail.onIncomingWebMessage(refusedAck, "https://app.pblabs.local", true) {})
      assertEquals(BridgePhase.AUTH_FAILED, bridgeFail.status.value.phase)
      assertTrue(bridgeFail.status.value.errorMessage.orEmpty().contains("EVENT_ERROR_LOGIN_BREAK_SESSION"))
      assertTrue(bridgeFail.status.value.errorMessage.orEmpty().contains("2147483904"))

      // Timeout scenario
      val bridgeTimeout =
        AuthBridgeController(
          config = validConfig(),
          initialSession = AuthSession("889", "Ghost", "dG9rZW4tdGltZW91dA==", 1000L),
          scope = scope,
          onUserExit = {},
          authTimeoutMs = 15_000L,
          monotonicClockMs = fakeClock,
        )
      assertTrue(bridgeTimeout.onIncomingWebMessage(okProbeJson(), "https://app.pblabs.local", true) {})
      assertFalse(bridgeTimeout.checkTimeout())
      fakeElapsed += 15_000L
      assertTrue(bridgeTimeout.checkTimeout())
      assertEquals(BridgePhase.AUTH_FAILED, bridgeTimeout.status.value.phase)
    } finally {
      scope.cancel()
    }
  }

  @Test
  fun webgl2_and_wasm_probe_failure_blocks_runtime_and_withholds_token() {
    val scope = CoroutineScope(SupervisorJob() + Dispatchers.Unconfined)
    try {
      val noWebGl = """{"type":"PROBE_RESULT","webgl2Supported":false,"wasmSupported":true,"es2022Supported":true,"frontendResourcesReady":true,"rendererInfo":"","error":"No WebGL2"}"""
      val parsed = WebRuntimeCompatibility.parseProbeJson(noWebGl)
      assertNotNull(parsed)
      assertFalse(parsed!!.isCompatible)
      assertTrue(parsed.blockingReasons().any { it.contains("WebGL2") })

      val bridge =
        AuthBridgeController(
          config = validConfig(),
          initialSession = AuthSession("55", "BlockedUser", "c2VjcmV0", 1000L),
          scope = scope,
          onUserExit = {},
        )
      val replies = mutableListOf<String>()
      assertTrue(bridge.onIncomingWebMessage(noWebGl, "https://app.pblabs.local", true) { replies += it })
      assertEquals(BridgePhase.COMPAT_BLOCKED, bridge.status.value.phase)
      assertTrue("Token tidak boleh dikirim jika WebGL2 gagal", replies.isEmpty())

      val noWasm = """{"type":"PROBE_RESULT","webgl2Supported":true,"wasmSupported":false,"es2022Supported":true,"frontendResourcesReady":true,"rendererInfo":"Adreno","error":"WASM failed"}"""
      val parsedWasm = WebRuntimeCompatibility.parseProbeJson(noWasm)!!
      assertFalse(parsedWasm.isCompatible)
      assertTrue(parsedWasm.blockingReasons().any { it.contains("WebAssembly") })
    } finally {
      scope.cancel()
    }
  }

  @Test
  fun assetInterceptor_enforces_failClosed_criticalIntegrity_and_nonCriticalTolerance() {
    val tmpDir = Files.createTempDirectory("pblabs_interceptor_test").toFile()
    try {
      val activeDir = File(tmpDir, "active")
      val critRel = "maps/mstation/visual.glb"
      val nonCritRel = "ui/cross/preview.png"

      val critBytes = "GLB_VALID_MAP_BYTES".toByteArray()
      val nonCritBytes = "PNG_PREVIEW_BYTES".toByteArray()
      File(activeDir, critRel).apply { parentFile?.mkdirs(); writeBytes(critBytes) }
      File(activeDir, nonCritRel).apply { parentFile?.mkdirs(); writeBytes(nonCritBytes) }

      val manifest =
        VerifiedAssetManifest(
          schema = 2,
          manifestVersion = 5L,
          minAppVersionCode = 1,
          baseUrl = "https://pb.example.org/assets",
          files =
            listOf(
              AssetFileEntry(critRel, AssetManifestVerifier.sha256Hex(critBytes), critBytes.size.toLong()),
              AssetFileEntry(nonCritRel, AssetManifestVerifier.sha256Hex(nonCritBytes), nonCritBytes.size.toLong()),
            ),
        )

      val cacheManager = AssetCacheManager(tmpDir)
      val bundleOpener =
        WebBundleOpener { path ->
          when (path) {
            "index.html" -> ByteArrayInputStream("<html></html>".toByteArray())
            "bundle/app.js" -> ByteArrayInputStream("console.log('ok');".toByteArray())
            else -> null
          }
        }

      // 1) Fail-closed when config is placeholder / manifest unverified
      val placeholderConfig =
        PblabsConfig(
          baseUrl = "https://pblabs.example.com",
          assetManifestUrl = "https://pblabs.example.com/assets/manifest.v2.json",
          manifestPublicKeyEd25519 = "UNCONFIGURED_ED25519_PUBKEY",
          appVersionCode = 1,
        )
      val unverifiedInterceptor = PblabsWebViewAssetInterceptor(bundleOpener, cacheManager, null, placeholderConfig)
      val unverifiedRes = unverifiedInterceptor.interceptWithOutcome(Uri.parse("https://app.pblabs.local/assets/$critRel"))
      assertEquals(AssetServeOutcome.BLOCKED_UNCONFIGURED_OR_UNVERIFIED, unverifiedRes.outcome)
      assertEquals(503, unverifiedRes.response?.statusCode)

      // 2) Verified manifest serves web bundle & verified asset cleanly
      var criticalErrors = 0
      var nonCriticalWarnings = 0
      val verifiedInterceptor =
        PblabsWebViewAssetInterceptor(
          webBundleOpener = bundleOpener,
          assetCacheManager = cacheManager,
          verifiedManifest = manifest,
          config = validConfig(),
          onCriticalAssetFailure = { _, _ -> criticalErrors++ },
          onNonCriticalWarning = { _, _ -> nonCriticalWarnings++ },
        )

      val htmlRes = verifiedInterceptor.interceptWithOutcome(Uri.parse("https://app.pblabs.local/index.html"))
      assertEquals(AssetServeOutcome.SERVED_WEB_BUNDLE, htmlRes.outcome)
      assertEquals("text/html", htmlRes.response?.mimeType)

      val jsRes = verifiedInterceptor.interceptWithOutcome(Uri.parse("https://app.pblabs.local/bundle/app.js"))
      assertEquals(AssetServeOutcome.SERVED_WEB_BUNDLE, jsRes.outcome)
      assertEquals("application/javascript", jsRes.response?.mimeType)

      val critOk = verifiedInterceptor.interceptWithOutcome(Uri.parse("https://app.pblabs.local/assets/$critRel"))
      assertEquals(AssetServeOutcome.SERVED_VERIFIED_ASSET, critOk.outcome)
      assertEquals(200, critOk.response?.statusCode)
      assertEquals(0, criticalErrors)

      // 3) Missing non-critical visual asset warns gracefully without blocking
      assertEquals(AssetCriticality.NON_CRITICAL_VISUAL, PblabsWebViewAssetInterceptor.classifyAsset("ui/missing.png"))
      val missingVisual = verifiedInterceptor.interceptWithOutcome(Uri.parse("https://app.pblabs.local/assets/ui/missing.png"))
      assertEquals(AssetServeOutcome.IGNORED_NON_CRITICAL_MISSING, missingVisual.outcome)
      assertEquals(404, missingVisual.response?.statusCode)
      assertEquals(0, criticalErrors)
      assertEquals(1, nonCriticalWarnings)

      // 4) Tampered SHA-256 on critical gameplay asset blocks gameplay
      val tamperedInterceptor =
        PblabsWebViewAssetInterceptor(
          webBundleOpener = bundleOpener,
          assetCacheManager = cacheManager,
          verifiedManifest = manifest,
          config = validConfig(),
          onCriticalAssetFailure = { _, _ -> criticalErrors++ },
        )
      File(activeDir, critRel).writeBytes("TAMPERED_MAP_BYTEZZ".toByteArray()) // same length (19) -> triggers SHA-256 mismatch!
      val tamperedRes = tamperedInterceptor.interceptWithOutcome(Uri.parse("https://app.pblabs.local/assets/$critRel"))
      assertEquals(AssetServeOutcome.BLOCKED_CRITICAL_FAILURE, tamperedRes.outcome)
      assertEquals(500, tamperedRes.response?.statusCode)
      assertEquals(1, criticalErrors)

      // 5) Path traversal & double-encoding & encoded slash blocked
      val traversalRes = tamperedInterceptor.interceptWithOutcome(Uri.parse("https://app.pblabs.local/assets/../secret.txt"))
      assertEquals(AssetServeOutcome.BLOCKED_UNSAFE_PATH, traversalRes.outcome)
      assertEquals(
        AssetServeOutcome.BLOCKED_UNSAFE_PATH,
        tamperedInterceptor.interceptWithOutcome(Uri.parse("https://app.pblabs.local/assets/%2e%2e/secret.txt")).outcome,
      )
      assertEquals(
        AssetServeOutcome.BLOCKED_UNSAFE_PATH,
        tamperedInterceptor.interceptWithOutcome(Uri.parse("https://app.pblabs.local/assets/%252e%252e/secret.txt")).outcome,
      )
      assertEquals(
        AssetServeOutcome.BLOCKED_UNSAFE_PATH,
        tamperedInterceptor.interceptWithOutcome(Uri.parse("https://app.pblabs.local/assets/maps%5cfoo.glb")).outcome,
      )
      assertEquals(
        AssetServeOutcome.BLOCKED_UNSAFE_PATH,
        tamperedInterceptor.interceptWithOutcome(Uri.parse("https://app.pblabs.local/assets/maps/a%00.glb")).outcome,
      )
      assertEquals(
        AssetServeOutcome.BLOCKED_UNSAFE_PATH,
        tamperedInterceptor.interceptWithOutcome(Uri.parse("https://app.pblabs.local/api%2flogin")).outcome,
      )

      // 6) Backend passthrough enforces https scheme, matching port, and no userInfo
      assertEquals(
        AssetServeOutcome.PASSTHROUGH_NETWORK,
        verifiedInterceptor.interceptWithOutcome(Uri.parse("https://pb.example.org/api/health")).outcome,
      )
      assertEquals(
        AssetServeOutcome.BLOCKED_UNCONFIGURED_OR_UNVERIFIED,
        verifiedInterceptor.interceptWithOutcome(Uri.parse("http://pb.example.org/api/health")).outcome,
      )
      assertEquals(
        AssetServeOutcome.BLOCKED_UNCONFIGURED_OR_UNVERIFIED,
        verifiedInterceptor.interceptWithOutcome(Uri.parse("https://pb.example.org:8443/api/health")).outcome,
      )
      assertEquals(
        AssetServeOutcome.BLOCKED_UNCONFIGURED_OR_UNVERIFIED,
        verifiedInterceptor.interceptWithOutcome(Uri.parse("https://user:pass@pb.example.org/api/health")).outcome,
      )

      // 7) Same-instance same-length overwrite with bumped lastModified triggers SHA-256 re-verification
      val critFile = File(activeDir, critRel)
      critFile.setLastModified(critFile.lastModified() + 5_000L)
      val recheckTampered = verifiedInterceptor.interceptWithOutcome(Uri.parse("https://app.pblabs.local/assets/$critRel"))
      assertEquals(AssetServeOutcome.BLOCKED_CRITICAL_FAILURE, recheckTampered.outcome)
      assertEquals(500, recheckTampered.response?.statusCode)
    } finally {
      tmpDir.deleteRecursively()
    }
  }

  @Test
  fun webViewHost_enforces_hardened_settings_singleton_lifecycle_and_crash_recovery() {
    val ctx = ApplicationProvider.getApplicationContext<Context>()
    val tmpDir = Files.createTempDirectory("pblabs_host_test").toFile()
    val scope = CoroutineScope(SupervisorJob() + Dispatchers.Unconfined)
    try {
      val interceptor =
        PblabsWebViewAssetInterceptor(
          webBundleOpener = WebBundleOpener { null },
          assetCacheManager = AssetCacheManager(tmpDir),
          verifiedManifest = null,
          config = validConfig(),
        )
      var attachRegistrations = 0
      var detachCount = 0
      val bridge =
        AuthBridgeController(
          config = validConfig(),
          initialSession = AuthSession("11", "HostUser", "dG9rZW4=", 1000L),
          scope = scope,
          onUserExit = {},
          isWebMessageListenerSupported = { true },
          listenerRegistrar = { _, _ -> attachRegistrations++ },
          listenerUnregistrar = { _ -> detachCount++ },
        )
      val lifecycleMessages = mutableListOf<String>()
      val host =
        PblabsWebViewHost(
          assetInterceptor = interceptor,
          bridgeController = bridge,
        )

      val wv1 = host.getOrAttachWebView(ctx)
      val wv2 = host.getOrAttachWebView(ctx)
      assertSame("Tidak boleh membuat WebView duplikat", wv1, wv2)
      assertEquals("WebMessageListener tidak boleh terdaftar dua kali", 1, attachRegistrations)
      assertTrue(bridge.isListenerAttached())

      val settings = wv1.settings
      assertTrue(settings.javaScriptEnabled)
      assertFalse(settings.allowFileAccess)
      assertFalse(settings.allowContentAccess)
      @Suppress("DEPRECATION")
      assertFalse(settings.allowFileAccessFromFileURLs)
      @Suppress("DEPRECATION")
      assertFalse(settings.allowUniversalAccessFromFileURLs)
      assertEquals(WebSettings.MIXED_CONTENT_NEVER_ALLOW, settings.mixedContentMode)

      assertFalse(
        "Navigasi ke domain eksternal harus diblokir",
        WebOriginPolicy.isAllowedTopLevelNavigation(Uri.parse("https://evil.example/phish")),
      )
      assertTrue(
        WebOriginPolicy.isAllowedTopLevelNavigation(Uri.parse("https://app.pblabs.local/index.html")),
      )

      // Inject probe to activate reply channel, then verify pause/resume dispatch
      assertTrue(
        bridge.onIncomingWebMessage(okProbeJson(), "https://app.pblabs.local", true) {
          lifecycleMessages += it
        },
      )
      host.onHostPause()
      host.onHostResume()
      assertTrue(lifecycleMessages.any { it.contains("\"action\":\"pause\"") })
      assertTrue(lifecycleMessages.any { it.contains("\"action\":\"resume\"") })

      // Verify pending state during HANDOFF_SENT before simulated renderer crash
      assertFalse(bridge.hasPendingSession())
      assertTrue(bridge.hasActiveNonce())
      assertTrue(bridge.hasActiveTimeoutJob())

      // Simulate onRenderProcessGone crash handling
      host.handleRenderProcessGone(wv1, didCrash = true, rendererPriorityAtExit = 2)
      assertNull(host.currentWebView())
      assertFalse(bridge.isListenerAttached())
      assertFalse(bridge.hasPendingSession())
      assertFalse(bridge.hasActiveNonce())
      assertFalse(bridge.hasActiveTimeoutJob())
      assertEquals(1, detachCount)
      val crash = host.crashState.value
      assertNotNull(crash)
      assertTrue(crash!!.didCrash)
      assertEquals(1, crash.crashCount)

      // Crash while still WAITING_PROBE must also wipe pendingSession
      val waitingBridge =
        AuthBridgeController(
          config = validConfig(),
          initialSession = AuthSession("12", "WaitingUser", "dG9rZW4td2FpdA==", 1000L),
          scope = scope,
          onUserExit = {},
          isWebMessageListenerSupported = { true },
          listenerRegistrar = { _, _ -> },
          listenerUnregistrar = { _ -> },
        )
      val waitingHost =
        PblabsWebViewHost(
          assetInterceptor = interceptor,
          bridgeController = waitingBridge,
        )
      assertTrue(waitingBridge.hasPendingSession())
      waitingHost.handleRenderProcessGone(null, didCrash = false, rendererPriorityAtExit = 0)
      assertFalse(waitingBridge.hasPendingSession())
      assertFalse(waitingBridge.hasActiveNonce())
      assertFalse(waitingBridge.hasActiveTimeoutJob())

      composeRule.setContent {
        PBLabsTheme {
          GameWebViewScreen(
            webViewHost = host,
            bridgeController = bridge,
            criticalAssetError = null,
            onRecoverHost = {},
            onRecheckAssets = {},
            onSignOut = {},
          )
        }
      }
      composeRule.waitForIdle()
      composeRule.onNodeWithTag("webview_error_overlay").assertIsDisplayed()
      composeRule.onNodeWithTag("webview_recover_button").assertIsDisplayed()

      host.dispose()
      assertEquals(BridgePhase.DISPOSED, bridge.status.value.phase)
    } finally {
      scope.cancel()
      tmpDir.deleteRecursively()
    }
  }
}
