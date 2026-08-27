# webview_ultra 🚀

[![pub package](https://img.shields.io/pub/v/webview_ultra.svg?color=blue)](https://pub.dev/packages/webview_ultra)
[![License: MIT](https://img.shields.io/badge/License-MIT-purple.svg)](https://opensource.org/licenses/MIT)
[![GitHub stars](https://img.shields.io/github/stars/Narukarudra10/webview_ultra?style=social)](https://github.com/Narukarudra10/webview_ultra)

An ultra-optimized, lightweight, and feature-complete multi-platform WebView plugin for Flutter.

Built directly on top of the official Google **`webview_flutter`** Pigeon engine (Android, iOS, macOS) and Microsoft Edge **WebView2** (Windows), **`webview_ultra`** delivers **100% of the advanced power of `flutter_inappwebview`** with **zero binary bloat (~200 KB vs ~6 MB)** and rock-solid engine stability.

---

## 🔗 Repository & Links

* **GitHub Repository**: [https://github.com/Narukarudra10/webview_ultra](https://github.com/Narukarudra10/webview_ultra)
* **Issue Tracker**: [https://github.com/Narukarudra10/webview_ultra/issues](https://github.com/Narukarudra10/webview_ultra/issues)
* **Example Application**: [example/](https://github.com/Narukarudra10/webview_ultra/tree/main/example)

---

## ✨ Feature Matrix & Comparison

| Feature | `webview_flutter` | `flutter_inappwebview` | `webview_ultra` 🚀 |
| :--- | :---: | :---: | :---: |
| **Binary Size / Overhead** | ~200 KB | ~5–8 MB (Heavy) | **~200 KB (Ultra Light)** |
| **Official Engine Stability** | ✅ Native Pigeon | ❌ Large custom surface | **✅ Official Pigeon Core** |
| **1-Line Drop-in Widget** | ❌ (30+ lines setup) | ❌ | **✅ Built-in UI & Shimmer** |
| **Reactive State (`ValueNotifier`)** | ❌ (Manual `setState`) | ❌ | **✅ Zero-Screen-Rebuild** |
| **Typed Bidirectional JS Bridge** | ❌ (Raw strings only) | ✅ | **✅ Typed JSON-RPC & Promises** |
| **User Scripts (`DocumentStart/End`)**| ⚠️ Limited | ✅ | **✅ Cross-Platform UserScript** |
| **Headless Off-Screen Webview** | ❌ | ✅ | **✅ `HeadlessWebviewUltra`** |
| **Modal In-App Browser** | ❌ | ✅ | **✅ `InAppBrowserUltra`** |
| **Cookie & Storage Manager** | ⚠️ Basic | ✅ | **✅ `CookieManagerUltra`** |
| **Content & Ad Blocker Engine** | ❌ | ✅ | **✅ Rule-based Regex Filter** |
| **Find on Page & Highlight** | ❌ | ✅ | **✅ `FindInteractionController`** |
| **JS Dialog Interceptions** | ⚠️ Complex | ✅ | **✅ `alert`, `confirm`, `prompt`** |
| **Platform Support** | Android, iOS, macOS | Android, iOS, Windows, macOS | **Android, iOS, macOS, Windows** |

---

## 📦 Installation

Add `webview_ultra` to your `pubspec.yaml`:

```yaml
dependencies:
  webview_ultra: ^0.0.3+4
```

Import the package in your Dart code:

```dart
import 'package:webview_ultra/webview_ultra.dart';
```

---

## 🚀 Quick Start Guide

### 1. Simple 1-Line Drop-in
Zero configuration needed. Progress bar, error handling, and hardware acceleration are enabled by default:

```dart
import 'package:flutter/material.dart';
import 'package:webview_ultra/webview_ultra.dart';

class SimpleWebViewPage extends StatelessWidget {
  const SimpleWebViewPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('WebviewUltra')),
      body: const WebviewUltra(
        initialUrl: 'https://flutter.dev',
        showProgressBar: true,
        pullToRefresh: true,
      ),
    );
  }
}
```

---

### 2. Zero-Screen-Rebuild Reactive State
`WebviewUltraController` exposes fine-grained `ValueNotifier` instances. UI subtrees update independently without triggering expensive parent widget rebuilds:

```dart
final controller = WebviewUltraController();

Scaffold(
  appBar: AppBar(
    // 1. Rebuilds ONLY the title text
    title: WebviewTitleBuilder(
      controller: controller,
      builder: (context, title, child) {
        return Text(title.isEmpty ? 'Loading...' : title);
      },
    ),
    actions: [
      // 2. Rebuilds ONLY the back/forward action buttons
      WebviewHistoryBuilder(
        controller: controller,
        builder: (context, history, child) {
          return IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: history.canGoBack ? () => controller.goBack() : null,
          );
        },
      ),
    ],
    // 3. Rebuilds ONLY the top progress bar
    bottom: PreferredSize(
      preferredSize: const Size.fromHeight(3.0),
      child: WebviewProgressBuilder(
        controller: controller,
        builder: (context, progress, child) {
          return progress < 1.0 
              ? LinearProgressIndicator(value: progress) 
              : const SizedBox.shrink();
        },
      ),
    ),
  ),
  body: WebviewUltra(
    controller: controller,
    initialUrl: 'https://flutter.dev',
  ),
);
```

---

### 3. Bidirectional Typed JS-to-Dart RPC Bridge
Execute typed Dart callbacks from JavaScript and receive Promise responses:

#### Dart Side:
```dart
controller.addJavaScriptHandler(
  handlerName: 'onUserLogin',
  callback: (args) {
    final token = args[0]['token'];
    print('User logged in: $token');
    return {'status': 'authenticated', 'timestamp': DateTime.now().toIso8601String()};
  },
);
```

#### JavaScript Side (inside Web page):
```javascript
// Compatible with both webview_ultra and flutter_inappwebview syntax:
window.webview_ultra.callHandler('onUserLogin', { token: 'auth_jwt_token_123' })
  .then(function(response) {
    console.log('Dart response:', response.status);
  });
```

---

### 4. Headless Webview (Background Execution)
Run WebViews completely off-screen without placing any widget into the widget tree (for token retrieval, web scraping, SSR pre-rendering, or preheating):

```dart
final headless = HeadlessWebviewUltra(
  initialUrl: 'https://flutter.dev',
  onPageFinished: (url) async {
    final title = await headless.evaluateJavascript('document.title');
    print('Page title fetched in background: $title');
    headless.dispose();
  },
);

await headless.run();
```

---

### 5. InAppBrowser Modal
Open a standalone modal browser complete with customizable navigation controls, dynamic address bar, reload, and close buttons:

```dart
InAppBrowserUltra.open(
  context: context,
  url: 'https://flutter.dev',
  title: 'Flutter Portal',
);
```

---

### 6. Cross-Platform Cookie Manager
Inspect, set, delete, and clear cookies across Android, iOS, macOS, and Windows:

```dart
// Set Cookie
await CookieManagerUltra.instance.setCookie(
  url: 'https://flutter.dev',
  name: 'session_id',
  value: 'xyz_789',
);

// Clear All Cookies
await CookieManagerUltra.instance.clearCookies();
```

---

### 7. Content & Ad Blocking Engine
Block requests and hide elements using regex filters, `ifDomain`, and `unlessDomain`:

```dart
final controller = WebviewUltraController(
  contentBlockers: [
    ContentBlocker(
      trigger: ContentBlockerTrigger(
        urlFilter: r'.*google-analytics\.com.*',
      ),
      action: const ContentBlockerAction(
        type: ContentBlockerActionType.block,
      ),
    ),
  ],
);
```

---

### 8. Find-on-Page Text Search & Highlighting
Search and traverse text occurrences directly on the rendered page:

```dart
// Find all matches on the page
final count = await controller.findController.findAll(findText: 'Flutter');

// Navigate to next or previous match
await controller.findController.findNext(forward: true);

// Clear highlights
await controller.findController.clearMatches();
```

---

## 🛠️ Multi-Platform Architecture

```
┌────────────────────────────────────────────────────────────────────────────────────────┐
│                                     WEBVIEW ULTRA                                      │
│               Unified Cross-Platform API (Android, iOS, macOS, Windows)                │
├──────────────────────────┬───────────────────────────┬─────────────────────────────────┤
│ 1. Reactive State & UI   │ 2. JavaScript & Interop   │ 3. Storage & Security           │
│  • ValueNotifier slices  │  • Typed JS RPC Bridge    │  • CookieManagerUltra           │
│  • WebviewUltra Widget   │  • UserScript Injection   │  • WebStorage & Cache           │
│  • Built-in Shimmer/Load │  • Alert/Confirm/Prompt   │  • HTTP Auth & Custom SSL       │
├──────────────────────────┼───────────────────────────┼─────────────────────────────────┤
│ 4. Advanced Browsers     │ 5. Hardware & Media       │ 6. Content & Utilities          │
│  • HeadlessWebviewUltra  │  • Auto File Chooser      │  • ContentBlocker Rules         │
│  • InAppBrowserUltra     │  • WebRTC / Camera / Mic  │  • Find-on-Page & Highlighting  │
│  • Desktop Window Props  │  • Download Interceptor   │  • PDF Export & Print Engine    │
├──────────────────────────┴───────────────────────────┴─────────────────────────────────┤
│                              Platform Engine Drivers                                    │
│  📱 Android:  webview_flutter_android (WebView + Texture Layer Hybrid Composition)      │
│  🍏 iOS:      webview_flutter_wkwebview (WKWebView + WKUserContentController)          │
│  💻 macOS:    webview_flutter_wkwebview (WKWebView Desktop Bridge)                     │
│  🪟 Windows:  Microsoft Edge WebView2 (Chromium Engine Native Binding)                 │
└────────────────────────────────────────────────────────────────────────────────────────┘
```

---

## 🤝 Contributing

Contributions are welcome! Please check out the [GitHub Issues](https://github.com/Narukarudra10/webview_ultra/issues) to report bugs or submit feature requests.

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](https://github.com/Narukarudra10/webview_ultra/blob/main/LICENSE) file for details.
