import 'package:webview_ultra_platform_interface/webview_ultra_platform_interface.dart';

/// Windows implementation of [WebviewUltraPlatform].
class WebviewUltraWindows extends MethodChannelWebviewUltra {
  /// Registers this class as the default instance of [WebviewUltraPlatform].
  static void registerWith() {
    WebviewUltraPlatform.instance = WebviewUltraWindows();
  }
}
