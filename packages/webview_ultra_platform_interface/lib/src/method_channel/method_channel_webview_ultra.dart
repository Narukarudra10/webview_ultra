import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../platform_interface/webview_ultra_platform.dart';
import '../types/webview_platform_callbacks.dart';
import '../types/webview_settings.dart';

/// MethodChannel implementation of [WebviewUltraPlatform].
class MethodChannelWebviewUltra extends WebviewUltraPlatform {
  final Map<int, MethodChannel> _channels = <int, MethodChannel>{};

  MethodChannel _channelFor(int viewId) {
    return _channels.putIfAbsent(
      viewId,
      () => MethodChannel('dev.webview_ultra.webview_$viewId'),
    );
  }

  @override
  Widget buildPlatformView({
    required BuildContext context,
    required int viewId,
    required WebviewSettings settings,
    required WebviewPlatformCallbacks callbacks,
    String? initialUrl,
  }) {
    final channel = _channelFor(viewId);
    channel.setMethodCallHandler((call) async {
      switch (call.method) {
        case 'onPageStarted':
          callbacks.onPageStarted?.call(call.arguments['url'] as String);
          break;
        case 'onPageFinished':
          callbacks.onPageFinished?.call(call.arguments['url'] as String);
          break;
        case 'onProgress':
          final progress = (call.arguments['progress'] as num).toDouble();
          callbacks.onProgress?.call(progress);
          break;
        case 'onTitleChanged':
          callbacks.onTitleChanged?.call(call.arguments['title'] as String);
          break;
        default:
          throw MissingPluginException('Unimplemented method: ${call.method}');
      }
    });

    final creationParams = <String, dynamic>{
      'initialUrl': initialUrl,
      'settings': settings.toMap(),
    };

    if (defaultTargetPlatform == TargetPlatform.android) {
      return AndroidView(
        viewType: 'dev.webview_ultra.webview',
        creationParams: creationParams,
        creationParamsCodec: const StandardMessageCodec(),
      );
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      return UiKitView(
        viewType: 'dev.webview_ultra.webview',
        creationParams: creationParams,
        creationParamsCodec: const StandardMessageCodec(),
      );
    }

    return Text('WebviewUltra is not supported on $defaultTargetPlatform');
  }

  @override
  Future<void> loadUrl(int viewId, String url, {Map<String, String>? headers}) async {
    await _channelFor(viewId).invokeMethod<void>('loadUrl', <String, dynamic>{
      'url': url,
      'headers': headers,
    });
  }

  @override
  Future<void> loadHtmlString(int viewId, String html, {String? baseUrl}) async {
    await _channelFor(viewId).invokeMethod<void>('loadHtmlString', <String, dynamic>{
      'html': html,
      'baseUrl': baseUrl,
    });
  }

  @override
  Future<void> reload(int viewId) async {
    await _channelFor(viewId).invokeMethod<void>('reload');
  }

  @override
  Future<void> goBack(int viewId) async {
    await _channelFor(viewId).invokeMethod<void>('goBack');
  }

  @override
  Future<void> goForward(int viewId) async {
    await _channelFor(viewId).invokeMethod<void>('goForward');
  }

  @override
  Future<bool> canGoBack(int viewId) async {
    final result = await _channelFor(viewId).invokeMethod<bool>('canGoBack');
    return result ?? false;
  }

  @override
  Future<bool> canGoForward(int viewId) async {
    final result = await _channelFor(viewId).invokeMethod<bool>('canGoForward');
    return result ?? false;
  }

  @override
  Future<String?> evaluateJavascript(int viewId, String code) async {
    return await _channelFor(viewId).invokeMethod<String>('evaluateJavascript', <String, dynamic>{
      'code': code,
    });
  }

  @override
  Future<void> addJavaScriptHandler(int viewId, String channelName) async {
    await _channelFor(viewId).invokeMethod<void>('addJavaScriptHandler', <String, dynamic>{
      'channelName': channelName,
    });
  }

  @override
  Future<void> removeJavaScriptHandler(int viewId, String channelName) async {
    await _channelFor(viewId).invokeMethod<void>('removeJavaScriptHandler', <String, dynamic>{
      'channelName': channelName,
    });
  }

  @override
  Future<void> clearCache(int viewId) async {
    await _channelFor(viewId).invokeMethod<void>('clearCache');
  }

  @override
  Future<void> setCustomUserAgent(int viewId, String userAgent) async {
    await _channelFor(viewId).invokeMethod<void>('setCustomUserAgent', <String, dynamic>{
      'userAgent': userAgent,
    });
  }
}
