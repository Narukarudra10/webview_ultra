# webview_ultra_platform_interface

A common platform interface for the [`webview_ultra`](https://pub.dev/packages/webview_ultra) plugin.

This package defines the abstract platform contract and shared data models (`WebviewState`, `WebviewHistoryState`, `WebviewSettings`, `WebviewNavigationRequest`, `JavaScriptMessage`) that all platform-specific implementation packages must implement.

## Usage

Platform-specific implementation packages (e.g. `webview_ultra_android`, `webview_ultra_ios`, `webview_ultra_web`) extend `WebviewUltraPlatform` and register themselves:

```dart
import 'package:webview_ultra_platform_interface/webview_ultra_platform_interface.dart';

class WebviewUltraMyPlatform extends WebviewUltraPlatform {
  static void registerWith() {
    WebviewUltraPlatform.instance = WebviewUltraMyPlatform();
  }
}
```

For app developers, please use the main app-facing package [`webview_ultra`](https://pub.dev/packages/webview_ultra).
