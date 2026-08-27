import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:webview_ultra_platform_interface/webview_ultra_platform_interface.dart';

/// Android implementation of [WebviewUltraPlatform].
class WebviewUltraAndroid extends MethodChannelWebviewUltra {
  /// Registers this class as the default instance of [WebviewUltraPlatform].
  static void registerWith() {
    WebviewUltraPlatform.instance = WebviewUltraAndroid();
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

    const viewType = 'dev.webview_ultra.webview';

    return PlatformViewLink(
      viewType: viewType,
      surfaceFactory: (context, controller) {
        return AndroidViewSurface(
          controller: controller as AndroidViewController,
          gestureRecognizers: const <Factory<OneSequenceGestureRecognizer>>{},
          hitTestBehavior: PlatformViewHitTestBehavior.opaque,
        );
      },
      onCreatePlatformView: (params) {
        return PlatformViewsService.initExpensiveAndroidView(
          id: params.id,
          viewType: viewType,
          layoutDirection: TextDirection.ltr,
          creationParams: creationParams,
          creationParamsCodec: const StandardMessageCodec(),
          onFocus: () {
            params.onFocusChanged(true);
          },
        )
          ..addOnPlatformViewCreatedListener(params.onPlatformViewCreated)
          ..create();
      },
    );
  }
}
