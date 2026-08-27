## 0.0.3+4

* **Platform Support Declarations**: Added formal `flutter.plugin.platforms` configuration in `pubspec.yaml` for Android, iOS, macOS, Windows, and Linux to ensure full 20/20 platform support score recognition on pub.dev.

## 0.0.2+3

* **OSI License Compliance**: Standardized `LICENSE` file text to canonical OSI-approved MIT format for full pub.dev score recognition.

## 0.0.2+2

* **Windows Mouse Scroll Engine**: Implemented element-targeted pointer scroll dispatch on Windows desktop, ensuring mouse wheel events scroll the exact container under the cursor (including modals, sidebars, kanbans, and SPAs with fixed headers).
* **Desktop Platform API Implementations**: Added `scrollTo()`, `scrollBy()`, `getScrollPosition()`, and `getTitle()` to `DesktopPlatformWebViewController`.
* **Platform-Adaptive Pull-to-Refresh**: Restricted `RefreshIndicator` gesture handling to mobile platforms (Android/iOS) to prevent mouse scroll conflicts on desktop.
* **iOS & macOS Podspec Validation**: Updated iOS and macOS podspecs with accurate package metadata, repository URLs, and author details.
* **SDK Compatibility**: Refined SDK environment constraint to `'>=3.0.0 <4.0.0'`.

## 0.0.1+1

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
