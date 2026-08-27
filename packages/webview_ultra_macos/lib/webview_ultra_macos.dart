import 'package:webview_ultra_platform_interface/webview_ultra_platform_interface.dart';

/// macOS implementation of [WebviewUltraPlatform].
class WebviewUltraMacOS extends MethodChannelWebviewUltra {
  /// Registers this class as the default instance of [WebviewUltraPlatform].
  static void registerWith() {
    WebviewUltraPlatform.instance = WebviewUltraMacOS();
  }
}
