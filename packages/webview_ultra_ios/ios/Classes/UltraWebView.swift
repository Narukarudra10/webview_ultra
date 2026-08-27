import Flutter
import UIKit
import WebKit

public class UltraWebView: NSObject, FlutterPlatformView, WKNavigationDelegate, WKUIDelegate, WKScriptMessageHandler {
  private var webView: WKWebView!
  private var methodChannel: FlutterMethodChannel

  public init(
    frame: CGRect,
    viewIdentifier viewId: Int64,
    arguments args: Any?,
    binaryMessenger messenger: FlutterBinaryMessenger
  ) {
    methodChannel = FlutterMethodChannel(name: "dev.webview_ultra.webview_\(viewId)", binaryMessenger: messenger)
    
    let configuration = WKWebViewConfiguration()
    let creationParams = args as? [String: Any]
    let settingsMap = creationParams?["settings"] as? [String: Any]
    
    if let inlineMedia = settingsMap?["allowsInlineMediaPlayback"] as? Bool {
      configuration.allowsInlineMediaPlayback = inlineMedia
    }
    
    webView = WKWebView(frame: frame, configuration: configuration)
    super.init()

    methodChannel.setMethodCallHandler(self.handle)
    webView.navigationDelegate = self
    webView.uiDelegate = self

    if let customUserAgent = settingsMap?["userAgent"] as? String {
      webView.customUserAgent = customUserAgent
    }

    if let initialUrl = creationParams?["initialUrl"] as? String, let url = URL(string: initialUrl) {
      webView.load(URLRequest(url: url))
    }

    webView.addObserver(self, forKeyPath: #keyPath(WKWebView.estimatedProgress), options: .new, context: nil)
    webView.addObserver(self, forKeyPath: #keyPath(WKWebView.title), options: .new, context: nil)
  }

  public func view() -> UIView {
    return webView
  }

  deinit {
    webView.removeObserver(self, forKeyPath: #keyPath(WKWebView.estimatedProgress))
    webView.removeObserver(self, forKeyPath: #keyPath(WKWebView.title))
  }

  public override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
    if keyPath == #keyPath(WKWebView.estimatedProgress) {
      methodChannel.invokeMethod("onProgress", arguments: ["progress": webView.estimatedProgress])
    } else if keyPath == #keyPath(WKWebView.title) {
      methodChannel.invokeMethod("onTitleChanged", arguments: ["title": webView.title ?? ""])
    }
  }

  public func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
    let urlString = webView.url?.absoluteString ?? ""
    methodChannel.invokeMethod("onPageStarted", arguments: ["url": urlString])
  }

  public func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
    let urlString = webView.url?.absoluteString ?? ""
    methodChannel.invokeMethod("onPageFinished", arguments: ["url": urlString])
  }

  public func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
    methodChannel.invokeMethod("onJavaScriptMessage", arguments: [
      "channelName": message.name,
      "message": "\(message.body)"
    ])
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "loadUrl":
      if let args = call.arguments as? [String: Any], let urlString = args["url"] as? String, let url = URL(string: urlString) {
        var request = URLRequest(url: url)
        if let headers = args["headers"] as? [String: String] {
          for (key, value) in headers {
            request.addValue(value, forHTTPHeaderField: key)
          }
        }
        webView.load(request)
        result(nil)
      } else {
        result(FlutterError(code: "INVALID_ARGUMENT", message: "URL invalid", details: nil))
      }
    case "loadHtmlString":
      if let args = call.arguments as? [String: Any], let html = args["html"] as? String {
        let baseUrl = (args["baseUrl"] as? String).flatMap { URL(string: $0) }
        webView.loadHTMLString(html, baseURL: baseUrl)
        result(nil)
      } else {
        result(nil)
      }
    case "reload":
      webView.reload()
      result(nil)
    case "goBack":
      if webView.canGoBack {
        webView.goBack()
      }
      result(nil)
    case "goForward":
      if webView.canGoForward {
        webView.goForward()
      }
      result(nil)
    case "canGoBack":
      result(webView.canGoBack)
    case "canGoForward":
      result(webView.canGoForward)
    case "evaluateJavascript":
      if let args = call.arguments as? [String: Any], let code = args["code"] as? String {
        webView.evaluateJavaScript(code) { val, err in
          if let res = val {
            result("\(res)")
          } else {
            result(nil)
          }
        }
      } else {
        result(nil)
      }
    case "addJavaScriptHandler":
      if let args = call.arguments as? [String: Any], let channelName = args["channelName"] as? String {
        webView.configuration.userContentController.add(self, name: channelName)
        result(nil)
      } else {
        result(nil)
      }
    case "removeJavaScriptHandler":
      if let args = call.arguments as? [String: Any], let channelName = args["channelName"] as? String {
        webView.configuration.userContentController.removeScriptMessageHandler(forName: channelName)
        result(nil)
      } else {
        result(nil)
      }
    case "clearCache":
      let dataTypes = WKWebsiteDataRecord.allWebsiteDataTypes()
      let dateFrom = Date(timeIntervalSince1970: 0)
      WKWebsiteDataStore.default().removeData(ofTypes: dataTypes, modifiedSince: dateFrom) {
        result(nil)
      }
    case "setCustomUserAgent":
      if let args = call.arguments as? [String: Any], let ua = args["userAgent"] as? String {
        webView.customUserAgent = ua
        result(nil)
      } else {
        result(nil)
      }
    default:
      result(FlutterMethodNotImplemented)
    }
  }
}
