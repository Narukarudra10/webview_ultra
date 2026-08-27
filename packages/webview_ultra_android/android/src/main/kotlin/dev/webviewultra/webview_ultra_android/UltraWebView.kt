package dev.webviewultra.webview_ultra_android

import android.content.Context
import android.os.Handler
import android.os.Looper
import android.view.View
import android.webkit.*
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.platform.PlatformView

class UltraWebView(
  context: Context,
  messenger: BinaryMessenger,
  viewId: Int,
  creationParams: Map<String, Any?>?
) : PlatformView, MethodChannel.MethodCallHandler {

  private val webView: WebView = WebView(context)
  private val methodChannel: MethodChannel = MethodChannel(messenger, "dev.webview_ultra.webview_$viewId")
  private val mainHandler: Handler = Handler(Looper.getMainLooper())

  init {
    methodChannel.setMethodCallHandler(this)
    configureSettings(creationParams)

    webView.webViewClient = object : WebViewClient() {
      override fun onPageStarted(view: WebView?, url: String?, favicon: android.graphics.Bitmap?) {
        super.onPageStarted(view, url, favicon)
        runOnMain {
          methodChannel.invokeMethod("onPageStarted", mapOf("url" to (url ?: "")))
        }
      }

      override fun onPageFinished(view: WebView?, url: String?) {
        super.onPageFinished(view, url)
        runOnMain {
          methodChannel.invokeMethod("onPageFinished", mapOf("url" to (url ?: "")))
        }
      }

      override fun onReceivedError(view: WebView?, request: WebResourceRequest?, error: WebResourceError?) {
        super.onReceivedError(view, request, error)
        runOnMain {
          methodChannel.invokeMethod("onError", mapOf("description" to (error?.description?.toString() ?: "Unknown error")))
        }
      }
    }

    webView.webChromeClient = object : WebChromeClient() {
      override fun onProgressChanged(view: WebView?, newProgress: Int) {
        super.onProgressChanged(view, newProgress)
        runOnMain {
          methodChannel.invokeMethod("onProgress", mapOf("progress" to newProgress / 100.0))
        }
      }

      override fun onReceivedTitle(view: WebView?, title: String?) {
        super.onReceivedTitle(view, title)
        runOnMain {
          methodChannel.invokeMethod("onTitleChanged", mapOf("title" to (title ?: "")))
        }
      }
    }

    val initialUrl = creationParams?.get("initialUrl") as? String
    if (!initialUrl.isNullOrEmpty()) {
      webView.loadUrl(initialUrl)
    }
  }

  private fun runOnMain(action: () -> Unit) {
    if (Looper.myLooper() == Looper.getMainLooper()) {
      action()
    } else {
      mainHandler.post(action)
    }
  }

  private fun configureSettings(params: Map<String, Any?>?) {
    val settingsMap = params?.get("settings") as? Map<String, Any?>
    webView.settings.apply {
      javaScriptEnabled = (settingsMap?.get("javaScriptEnabled") as? Boolean) ?: true
      domStorageEnabled = true
      allowFileAccess = (settingsMap?.get("allowFileAccess") as? Boolean) ?: false
      mediaPlaybackRequiresUserGesture = (settingsMap?.get("mediaPlaybackRequiresUserGesture") as? Boolean) ?: false
      
      val customUserAgent = settingsMap?.get("userAgent") as? String
      if (!customUserAgent.isNullOrEmpty()) {
        userAgentString = customUserAgent
      }
    }

    val bgColor = settingsMap?.get("backgroundColor") as? Int
    if (bgColor != null) {
      webView.setBackgroundColor(bgColor)
    }
  }

  override fun getView(): View = webView

  override fun dispose() {
    methodChannel.setMethodCallHandler(null)
    webView.stopLoading()
    webView.destroy()
  }

  override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
    when (call.method) {
      "loadUrl" -> {
        val url = call.argument<String>("url")
        val headers = call.argument<Map<String, String>>("headers")
        if (url != null) {
          if (headers != null) {
            webView.loadUrl(url, headers)
          } else {
            webView.loadUrl(url)
          }
          result.success(null)
        } else {
          result.error("INVALID_ARGUMENT", "URL cannot be null", null)
        }
      }
      "loadHtmlString" -> {
        val html = call.argument<String>("html") ?: ""
        val baseUrl = call.argument<String>("baseUrl")
        webView.loadDataWithBaseURL(baseUrl, html, "text/html", "UTF-8", null)
        result.success(null)
      }
      "reload" -> {
        webView.reload()
        result.success(null)
      }
      "goBack" -> {
        if (webView.canGoBack()) {
          webView.goBack()
        }
        result.success(null)
      }
      "goForward" -> {
        if (webView.canGoForward()) {
          webView.goForward()
        }
        result.success(null)
      }
      "canGoBack" -> {
        result.success(webView.canGoBack())
      }
      "canGoForward" -> {
        result.success(webView.canGoForward())
      }
      "evaluateJavascript" -> {
        val code = call.argument<String>("code") ?: ""
        webView.evaluateJavascript(code) { valResult ->
          runOnMain {
            result.success(valResult)
          }
        }
      }
      "addJavaScriptHandler" -> {
        val channelName = call.argument<String>("channelName") ?: ""
        webView.addJavascriptInterface(WebAppInterface(channelName), channelName)
        result.success(null)
      }
      "removeJavaScriptHandler" -> {
        val channelName = call.argument<String>("channelName") ?: ""
        webView.removeJavascriptInterface(channelName)
        result.success(null)
      }
      "clearCache" -> {
        webView.clearCache(true)
        result.success(null)
      }
      "setCustomUserAgent" -> {
        val ua = call.argument<String>("userAgent") ?: ""
        webView.settings.userAgentString = ua
        result.success(null)
      }
      else -> result.notImplemented()
    }
  }

  inner class WebAppInterface(private val channelName: String) {
    @android.webkit.JavascriptInterface
    fun postMessage(message: String) {
      runOnMain {
        methodChannel.invokeMethod(
          "onJavaScriptMessage",
          mapOf("channelName" to channelName, "message" to message)
        )
      }
    }
  }
}
