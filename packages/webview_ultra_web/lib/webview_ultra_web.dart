import 'dart:async';
import 'dart:js_interop';
import 'dart:ui_web' as ui_web;
import 'package:flutter/widgets.dart';
import 'package:flutter_web_plugins/flutter_web_plugins.dart';
import 'package:web/web.dart' as web;
import 'package:webview_ultra_platform_interface/webview_ultra_platform_interface.dart';

/// Web implementation of [WebviewUltraPlatform].
class WebviewUltraWeb extends WebviewUltraPlatform {
  /// Registers this class as the default instance of [WebviewUltraPlatform].
  static void registerWith(Registrar registrar) {
    WebviewUltraPlatform.instance = WebviewUltraWeb();
  }

  final Map<int, web.HTMLIFrameElement> _iframes = <int, web.HTMLIFrameElement>{};
  final Map<int, StreamSubscription<web.MessageEvent>> _messageSubscriptions =
      <int, StreamSubscription<web.MessageEvent>>{};

  @override
  Widget buildPlatformView({
    required BuildContext context,
    required int viewId,
    required WebviewSettings settings,
    required WebviewPlatformCallbacks callbacks,
    String? initialUrl,
  }) {
    final viewType = 'dev.webview_ultra.iframe_$viewId';

    if (!_iframes.containsKey(viewId)) {
      final iframe = web.document.createElement('iframe') as web.HTMLIFrameElement
        ..style.border = 'none'
        ..style.width = '100%'
        ..style.height = '100%';

      if (initialUrl != null) {
        iframe.src = initialUrl;
      }

      callbacks.onPageStarted?.call(initialUrl ?? '');

      iframe.onLoad.listen((_) {
        callbacks.onPageFinished?.call(iframe.src);
        callbacks.onProgress?.call(1.0);
      });

      _iframes[viewId] = iframe;

      ui_web.platformViewRegistry.registerViewFactory(
        viewType,
        (int id) => iframe,
      );

      final sub = web.window.onMessage.listen((web.MessageEvent event) {
        if (event.data != null) {
          final dataStr = event.data.toString();
          callbacks.onJavaScriptMessage?.call(
            JavaScriptMessage(channelName: 'webPostMessage', message: dataStr),
          );
        }
      });
      _messageSubscriptions[viewId] = sub;
    }

    return HtmlElementView(viewType: viewType);
  }

  @override
  Future<void> loadUrl(int viewId, String url, {Map<String, String>? headers}) async {
    final iframe = _iframes[viewId];
    if (iframe != null) {
      iframe.src = url;
    }
  }

  @override
  Future<void> loadHtmlString(int viewId, String html, {String? baseUrl}) async {
    final iframe = _iframes[viewId];
    if (iframe != null) {
      iframe.setAttribute('srcdoc', html);
    }
  }


  @override
  Future<void> reload(int viewId) async {
    final iframe = _iframes[viewId];
    if (iframe != null) {
      iframe.contentWindow?.location.reload();
    }
  }

  @override
  Future<void> goBack(int viewId) async {
    final iframe = _iframes[viewId];
    if (iframe != null) {
      iframe.contentWindow?.history.back();
    }
  }

  @override
  Future<void> goForward(int viewId) async {
    final iframe = _iframes[viewId];
    if (iframe != null) {
      iframe.contentWindow?.history.forward();
    }
  }

  @override
  Future<bool> canGoBack(int viewId) async {
    return false;
  }

  @override
  Future<bool> canGoForward(int viewId) async {
    return false;
  }

  @override
  Future<String?> evaluateJavascript(int viewId, String code) async {
    final iframe = _iframes[viewId];
    if (iframe != null && iframe.contentWindow != null) {
      iframe.contentWindow?.postMessage(code.toJS, '*'.toJS);
    }
    return null;
  }

  @override
  Future<void> addJavaScriptHandler(int viewId, String channelName) async {}

  @override
  Future<void> removeJavaScriptHandler(int viewId, String channelName) async {}

  @override
  Future<void> clearCache(int viewId) async {}

  @override
  Future<void> setCustomUserAgent(int viewId, String userAgent) async {}
}
