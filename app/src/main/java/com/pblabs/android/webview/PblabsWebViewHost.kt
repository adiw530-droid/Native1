package com.pblabs.android.webview

import android.annotation.SuppressLint
import android.content.Context
import android.content.pm.ApplicationInfo
import android.graphics.Color
import android.os.Build
import android.view.ViewGroup
import android.webkit.RenderProcessGoneDetail
import android.webkit.WebResourceError
import android.webkit.WebResourceRequest
import android.webkit.WebResourceResponse
import android.webkit.WebSettings
import android.webkit.WebView
import android.webkit.WebViewClient
import com.pblabs.android.runtime.CompatChecker
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow

data class WebViewCrashEvent(
  val didCrash: Boolean,
  val rendererPriorityAtExit: Int,
  val crashCount: Int,
)

/**
 * Pengelola host tunggal WebView PBLabs yang mengintegrasikan:
 * - Konfigurasi keamanan WebSettings (tanpa akses file/universal access; debugging hanya aktif pada build debuggable).
 * - Guard anti-duplikasi instance WebView dan anti-duplikasi WebMessageListener.
 * - Integrasi lifecycle Activity/Compose (pause, resume, mute media saat background, serta pembersihan aman).
 * - Penanganan `onRenderProcessGone` tanpa membunuh proses aplikasi atau reload membabi-buta saat crash berulang.
 */
class PblabsWebViewHost(
  private val assetInterceptor: PblabsWebViewAssetInterceptor,
  private val bridgeController: AuthBridgeController,
  private val onCriticalAssetError: (path: String, reason: String) -> Unit = { _, _ -> },
  private val onRenderProcessCrashed: (WebViewCrashEvent) -> Unit = {},
) {
  private var activeWebView: WebView? = null
  private var hostContainer: ViewGroup? = null
  private var isLoaded = false
  private var crashCount = 0

  private val _crashState = MutableStateFlow<WebViewCrashEvent?>(null)
  val crashState: StateFlow<WebViewCrashEvent?> = _crashState.asStateFlow()

  fun currentWebView(): WebView? = activeWebView

  fun getOrAttachWebView(context: Context): WebView {
    activeWebView?.let { existing ->
      (existing.parent as? ViewGroup)?.removeView(existing)
      return existing
    }

    val isDebuggable = (context.applicationInfo.flags and ApplicationInfo.FLAG_DEBUGGABLE) != 0
    if (CompatChecker.inspect(context).chromiumMajorVersion != null) {
      runCatching { WebView.setWebContentsDebuggingEnabled(isDebuggable) }
    }

    val webView = WebView(context).apply {
      setBackgroundColor(Color.BLACK)
      layoutParams =
        ViewGroup.LayoutParams(
          ViewGroup.LayoutParams.MATCH_PARENT,
          ViewGroup.LayoutParams.MATCH_PARENT,
        )
      configureWebSettings(settings)
      webViewClient = createWebViewClient()
    }

    bridgeController.attachToWebView(webView)
    activeWebView = webView
    if (!isLoaded) {
      isLoaded = true
      webView.loadUrl(WebOriginPolicy.ENTRYPOINT_URL)
    }
    return webView
  }

  @SuppressLint("SetJavaScriptEnabled")
  fun configureWebSettings(settings: WebSettings) {
    settings.javaScriptEnabled = true
    settings.domStorageEnabled = true
    @Suppress("DEPRECATION")
    settings.databaseEnabled = false
    settings.allowFileAccess = false
    settings.allowContentAccess = false
    @Suppress("DEPRECATION")
    settings.allowFileAccessFromFileURLs = false
    @Suppress("DEPRECATION")
    settings.allowUniversalAccessFromFileURLs = false
    settings.mixedContentMode = WebSettings.MIXED_CONTENT_NEVER_ALLOW
    settings.mediaPlaybackRequiresUserGesture = false
    settings.javaScriptCanOpenWindowsAutomatically = false
    settings.setSupportMultipleWindows(false)
    settings.setGeolocationEnabled(false)
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
      settings.safeBrowsingEnabled = true
    }
  }

  private fun createWebViewClient(): WebViewClient =
    object : WebViewClient() {
      override fun shouldInterceptRequest(
        view: WebView?,
        request: WebResourceRequest?,
      ): WebResourceResponse? {
        val url = request?.url ?: return null
        return assetInterceptor.intercept(url)
      }

      override fun shouldOverrideUrlLoading(
        view: WebView?,
        request: WebResourceRequest?,
      ): Boolean {
        val uri = request?.url
        // Izinkan navigasi top-level hanya pada origin aplikasi resmi; blokir seluruh URL eksternal/file/intent.
        return !WebOriginPolicy.isAllowedTopLevelNavigation(uri)
      }

      override fun onReceivedError(
        view: WebView?,
        request: WebResourceRequest?,
        error: WebResourceError?,
      ) {
        if (request?.isForMainFrame == true) {
          val path = request.url?.path ?: "/index.html"
          onCriticalAssetError(path, error?.description?.toString() ?: "Gagal memuat entrypoint WebView.")
        }
      }

      override fun onRenderProcessGone(
        view: WebView?,
        detail: RenderProcessGoneDetail?,
      ): Boolean {
        val didCrash = detail?.didCrash() ?: true
        val priority =
          if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            detail?.rendererPriorityAtExit() ?: 0
          } else {
            0
          }
        handleRenderProcessGone(view, didCrash, priority)
        return true
      }
    }

  /**
   * Dapat dipanggil langsung oleh `onRenderProcessGone` maupun unit test Robolectric untuk memverifikasi
   * pembersihan instance WebView mati tanpa me-reload membabi-buta.
   */
  fun handleRenderProcessGone(
    view: WebView?,
    didCrash: Boolean,
    rendererPriorityAtExit: Int,
  ) {
    crashCount += 1
    val target = view ?: activeWebView
    bridgeController.cancelPendingHandoffAndClearToken()
    if (target != null) {
      (target.parent as? ViewGroup)?.removeView(target)
      runCatching { target.stopLoading() }
      runCatching { target.destroy() }
    }
    activeWebView = null
    isLoaded = false
    val event =
      WebViewCrashEvent(
        didCrash = didCrash,
        rendererPriorityAtExit = rendererPriorityAtExit,
        crashCount = crashCount,
      )
    _crashState.value = event
    onRenderProcessCrashed(event)
  }

  fun onHostPause() {
    bridgeController.dispatchLifecycleAction("pause")
    activeWebView?.let { wv ->
      runCatching { wv.onPause() }
      runCatching { wv.pauseTimers() }
    }
  }

  fun onHostResume() {
    activeWebView?.let { wv ->
      runCatching { wv.resumeTimers() }
      runCatching { wv.onResume() }
    }
    bridgeController.dispatchLifecycleAction("resume")
  }

  fun clearCrashState() {
    _crashState.value = null
  }

  fun dispose() {
    bridgeController.dispose()
    activeWebView?.let { wv ->
      (wv.parent as? ViewGroup)?.removeView(wv)
      runCatching { wv.stopLoading() }
      runCatching { wv.loadUrl("about:blank") }
      runCatching { wv.clearHistory() }
      runCatching { wv.removeAllViews() }
      runCatching { wv.destroy() }
    }
    hostContainer = null
    activeWebView = null
    isLoaded = false
  }
}
