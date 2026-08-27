import 'package:flutter/widgets.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import '../method_channel/method_channel_webview_ultra.dart';
import '../types/webview_history_state.dart';
import '../types/webview_platform_callbacks.dart';
import '../types/webview_settings.dart';

/// The interface that platform-specific implementations of webview_ultra must extend.
abstract class WebviewUltraPlatform extends PlatformInterface {
  /// Constructs a [WebviewUltraPlatform].
  WebviewUltraPlatform() : super(token: _token);

  static final Object _token = Object();

  static WebviewUltraPlatform _instance = MethodChannelWebviewUltra();

  /// The default instance of [WebviewUltraPlatform] to use.
  static WebviewUltraPlatform get instance => _instance;

  /// Platform-specific plugins set this with their own implementation.
  static set instance(WebviewUltraPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  /// Builds a platform view for the given params and callbacks.
  Widget buildPlatformView({
    required BuildContext context,
    required int viewId,
    required WebviewSettings settings,
    required WebviewPlatformCallbacks callbacks,
    String? initialUrl,
  }) {
    throw UnimplementedError('buildPlatformView() has not been implemented.');
  }

  /// Loads the given [url] in the WebView with optional [headers].
  Future<void> loadUrl(int viewId, String url, {Map<String, String>? headers}) {
    throw UnimplementedError('loadUrl() has not been implemented.');
  }

  /// Loads raw [html] string in the WebView with optional [baseUrl].
  Future<void> loadHtmlString(int viewId, String html, {String? baseUrl}) {
    throw UnimplementedError('loadHtmlString() has not been implemented.');
  }

  /// Reloads the current page.
  Future<void> reload(int viewId) {
    throw UnimplementedError('reload() has not been implemented.');
  }

  /// Navigates back in history.
  Future<void> goBack(int viewId) {
    throw UnimplementedError('goBack() has not been implemented.');
  }

  /// Navigates forward in history.
  Future<void> goForward(int viewId) {
    throw UnimplementedError('goForward() has not been implemented.');
  }

  /// Checks if navigating back is available.
  Future<bool> canGoBack(int viewId) {
    throw UnimplementedError('canGoBack() has not been implemented.');
  }

  /// Checks if navigating forward is available.
  Future<bool> canGoForward(int viewId) {
    throw UnimplementedError('canGoForward() has not been implemented.');
  }

  /// Gets the current history state.
  Future<WebviewHistoryState> getHistoryState(int viewId) async {
    final back = await canGoBack(viewId);
    final forward = await canGoForward(viewId);
    return WebviewHistoryState(canGoBack: back, canGoForward: forward);
  }

  /// Evaluates JavaScript code and returns the result string.
  Future<String?> evaluateJavascript(int viewId, String code) {
    throw UnimplementedError('evaluateJavascript() has not been implemented.');
  }

  /// Registers a JavaScript message handler channel.
  Future<void> addJavaScriptHandler(int viewId, String channelName) {
    throw UnimplementedError(
        'addJavaScriptHandler() has not been implemented.');
  }

  /// Unregisters a JavaScript message handler channel.
  Future<void> removeJavaScriptHandler(int viewId, String channelName) {
    throw UnimplementedError(
        'removeJavaScriptHandler() has not been implemented.');
  }

  /// Clears web view cache.
  Future<void> clearCache(int viewId) {
    throw UnimplementedError('clearCache() has not been implemented.');
  }

  /// Sets custom User-Agent string.
  Future<void> setCustomUserAgent(int viewId, String userAgent) {
    throw UnimplementedError('setCustomUserAgent() has not been implemented.');
  }
}
