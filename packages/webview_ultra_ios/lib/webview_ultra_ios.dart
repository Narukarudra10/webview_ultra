import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:webview_ultra_platform_interface/webview_ultra_platform_interface.dart';

/// iOS implementation of [WebviewUltraPlatform].
class WebviewUltraIOS extends MethodChannelWebviewUltra {
  /// Registers this class as the default instance of [WebviewUltraPlatform].
  static void registerWith() {
    WebviewUltraPlatform.instance = WebviewUltraIOS();
  }

  @override
  Widget buildPlatformView({
    required BuildContext context,
    required int viewId,
    required WebviewSettings settings,
    required WebviewPlatformCallbacks callbacks,
    String? initialUrl,
  }) {
    final creationParams = <String, dynamic>{
      'initialUrl': initialUrl,
      'settings': settings.toMap(),
    };

    return UiKitView(
      viewType: 'dev.webview_ultra.webview',
      onPlatformViewCreated: (int id) {
        // iOS View Created
      },
      creationParams: creationParams,
      creationParamsCodec: const StandardMessageCodec(),
    );
  }
}
