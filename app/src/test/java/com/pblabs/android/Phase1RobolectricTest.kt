package com.pblabs.android

import android.content.Context
import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.assertTextEquals
import androidx.compose.ui.test.junit4.createComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.performClick
import androidx.compose.ui.test.performTextInput
import androidx.datastore.preferences.core.PreferenceDataStoreFactory
import androidx.test.core.app.ApplicationProvider
import com.pblabs.android.assets.AssetSyncProgress
import com.pblabs.android.assets.AssetSyncStage
import com.pblabs.android.runtime.CompatibilityReport
import com.pblabs.android.runtime.RuntimeProbeStage
import com.pblabs.android.security.AuthSession
import com.pblabs.android.security.CryptoTokenStore
import com.pblabs.android.security.SessionCipher
import com.pblabs.android.ui.screens.AssetLoadingScreen
import com.pblabs.android.ui.screens.AuthScreen
import com.pblabs.android.ui.screens.SplashScreen
import com.pblabs.android.ui.theme.PBLabsTheme
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.runBlocking
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Rule
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config
import java.io.File
import java.nio.file.Files

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [36])
class Phase1RobolectricTest {
  @get:Rule
  val composeRule = createComposeRule()

  @Test
  fun manifest_and_package_identity_match_spec() {
    val ctx = ApplicationProvider.getApplicationContext<Context>()
    assertEquals("PBLabs", ctx.getString(R.string.app_name))
    assertEquals("com.pblabs.android", ctx.packageName)
  }

  @Test
  fun cryptoTokenStore_encrypts_and_clears_session_without_plaintext_storage() =
    runBlocking {
      val tmpDir = Files.createTempDirectory("pblabs_ds_test").toFile()
      val dsFile = File(tmpDir, "pblabs_auth.preferences_pb")
      try {
        val ds =
          PreferenceDataStoreFactory.create(
            scope = CoroutineScope(SupervisorJob() + Dispatchers.IO),
            produceFile = { dsFile },
          )
        val xorTestCipher =
          object : SessionCipher {
            override fun encrypt(plaintext: ByteArray): ByteArray =
              plaintext.map { (it.toInt() xor 0x5A).toByte() }.toByteArray()

            override fun decrypt(ciphertextWithIv: ByteArray): ByteArray =
              ciphertextWithIv.map { (it.toInt() xor 0x5A).toByte() }.toByteArray()
          }
        val store = CryptoTokenStore(ds, xorTestCipher)
        val session = AuthSession("99", "ScoutOne", "c2VjcmV0VG9rZW4=", 1000L)
        store.saveSession(session)
        store.setLastVerifiedManifestVersion(12L)

        val rawBytes = dsFile.readBytes().toString(Charsets.UTF_8)
        assertFalse("Token tidak boleh tersimpan plaintext", rawBytes.contains("c2VjcmV0VG9rZW4="))
        assertFalse("toString tidak boleh membocorkan token", session.toString().contains("c2VjcmV0VG9rZW4="))

        val loaded = store.loadSession()
        assertEquals(session, loaded)

        store.clearSession()
        assertNull(store.loadSession())
        // Anti-rollback manifest version MUST survive logout.
        assertEquals(12L, store.getLastVerifiedManifestVersion())

        // Simulated invalidated AndroidKeyStore key on decrypt clears corrupted session safely without losing anti-rollback state.
        store.saveSession(session)
        val brokenCipher =
          object : SessionCipher {
            override fun encrypt(plaintext: ByteArray): ByteArray = plaintext
            override fun decrypt(ciphertextWithIv: ByteArray): ByteArray {
              throw java.security.InvalidKeyException("Simulated KeyPermanentlyInvalidatedException")
            }
          }
        val invalidatedStore = CryptoTokenStore(ds, brokenCipher)
        assertNull(invalidatedStore.loadSession())
        assertEquals(12L, invalidatedStore.getLastVerifiedManifestVersion())
      } finally {
        tmpDir.deleteRecursively()
      }
    }

  @Test
  fun splash_screen_renders_logo_only() {
    val okCompat =
      CompatibilityReport(
        webViewPackageName = "com.google.android.webview",
        webViewVersionName = "124.0.0.0",
        chromiumMajorVersion = 124,
        hasWebMessageListener = true,
        hasDocumentStartScript = true,
        es2022Supported = true,
        wasmCapableByBaseline = true,
        webGl2CapableByBaseline = true,
        probeStage = RuntimeProbeStage.PRECHECK_STATIC,
        blockers = emptyList(),
      )
    composeRule.setContent {
      PBLabsTheme {
        SplashScreen(compatReport = okCompat, onRetryCompat = {})
      }
    }
    composeRule.waitForIdle()
    composeRule.onNodeWithTag("splash_screen").assertIsDisplayed()
    composeRule.onNodeWithTag("pblabs_brand_logo").assertIsDisplayed()
  }

  @Test
  fun auth_screen_submits_credentials() {
    var submittedUser = ""
    var submittedPass = ""
    composeRule.setContent {
      PBLabsTheme {
        AuthScreen(
          isLoading = false,
          errorMessage = null,
          configMissing = false,
          onLogin = { u, p -> submittedUser = u; submittedPass = p },
          onRegister = { _, _, _ -> },
        )
      }
    }
    composeRule.waitForIdle()
    composeRule.onNodeWithTag("auth_username_input").performTextInput("AgentPB")
    composeRule.onNodeWithTag("auth_password_input").performTextInput("pass1234")
    composeRule.onNodeWithTag("auth_submit_button").performClick()
    composeRule.waitForIdle()
    assertEquals("AgentPB", submittedUser)
    assertEquals("pass1234", submittedPass)
  }

  @Test
  fun loading_screen_renders_actual_percentage() {
    composeRule.setContent {
      PBLabsTheme {
        AssetLoadingScreen(
          progress = AssetSyncProgress(AssetSyncStage.DOWNLOADING, 42, 42L, 100L, "maps/mstation.glb"),
          onRetry = {},
          onSignOut = {},
        )
      }
    }
    composeRule.waitForIdle()
    composeRule.onNodeWithTag("loading_percent_text").assertTextEquals("42%")
  }
}
