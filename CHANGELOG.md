## 0.0.1+11

* **Initial Release of `webview_ultra`**: An ultra-optimized, lightweight, and feature-complete multi-platform webview plugin for Flutter.
* **Core Foundation**: Built on the official Google-maintained `webview_flutter` Pigeon engine (Android, iOS, macOS) and Microsoft Edge WebView2 (Windows).
* **Zero-Screen-Rebuild Architecture**: Fine-grained `ValueNotifier` reactive slices (`progress`, `url`, `title`, `isLoading`, `history`, `error`, `composite state`) and dedicated builder widgets (`WebviewProgressBuilder`, `WebviewUrlBuilder`, `WebviewTitleBuilder`, `WebviewHistoryBuilder`, `WebviewStateBuilder`).
* **Bidirectional JS RPC Bridge**: Typed `JavaScriptBridge` supporting Promise-based communication via `window.webview_ultra.callHandler()` and `window.flutter_inappwebview.callHandler()`.
* **User Scripts**: Cross-platform script injection at `atDocumentStart` and `atDocumentEnd`.
* **Headless Webview**: `HeadlessWebviewUltra` for running off-screen background tasks, web scraping, and token retrieval without widget tree attachment.
* **InAppBrowser Modal**: `InAppBrowserUltra` with customizable navigation bars, dynamic address bar, and history controls.
* **Cookie & Storage Manager**: `CookieManagerUltra` for setting, getting, and clearing cookies across platforms.
* **Content Blocker Engine**: `ContentBlocker` with regex matching, `ifDomain`, and `unlessDomain` rules.
* **Find on Page**: `FindInteractionController` with text highlight spans and forward/backward match traversal.
* **JS Dialog Interceptions**: Custom Dart handlers for `onJsAlert`, `onJsConfirm`, and `onJsPrompt`.
