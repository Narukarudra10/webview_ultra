import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';
import 'package:webview_windows/webview_windows.dart' as win;

/// Desktop and fallback platform implementation for [WebViewPlatform].
class DesktopWebViewPlatform extends WebViewPlatform {
  /// Registers this class as the default instance of [WebViewPlatform].
  static void registerWith() {
    WebViewPlatform.instance = DesktopWebViewPlatform();
  }

  @override
  PlatformWebViewController createPlatformWebViewController(
    PlatformWebViewControllerCreationParams params,
  ) {
    return DesktopPlatformWebViewController(params);
  }

  @override
  PlatformNavigationDelegate createPlatformNavigationDelegate(
    PlatformNavigationDelegateCreationParams params,
  ) {
    return DesktopPlatformNavigationDelegate(params);
  }

  @override
  PlatformWebViewWidget createPlatformWebViewWidget(
    PlatformWebViewWidgetCreationParams params,
  ) {
    return DesktopPlatformWebViewWidget(params);
  }

  @override
  PlatformWebViewCookieManager createPlatformCookieManager(
    PlatformWebViewCookieManagerCreationParams params,
  ) {
    return DesktopPlatformWebViewCookieManager(params);
  }
}

/// Desktop implementation of [PlatformWebViewController].
class DesktopPlatformWebViewController extends PlatformWebViewController {
  /// Constructs a [DesktopPlatformWebViewController].
  DesktopPlatformWebViewController(super.params)
      : super.implementation() {
    _winController = win.WebviewController();
    _initWindowsController();
  }

  late final win.WebviewController _winController;
  final Completer<void> _initCompleter = Completer<void>();
  String _currentUrl = '';
  DesktopPlatformNavigationDelegate? _navigationDelegate;
  final Map<String, void Function(JavaScriptMessage)> _jsChannels = {};

  /// Access to underlying Windows controller if on Windows.
  win.WebviewController? get windowsController => _winController;

  void _initWindowsController() async {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.windows) {
      try {
        await _winController.initialize();
        if (!_initCompleter.isCompleted) {
          _initCompleter.complete();
        }

        _winController.url.listen((url) {
          _currentUrl = url;
          _navigationDelegate?.notifyUrlChanged(url);
          _navigationDelegate?.notifyPageFinished(url);
        });

        _winController.loadingState.listen((state) {
          if (state == win.LoadingState.loading) {
            _navigationDelegate?.notifyPageStarted(_currentUrl);
            _navigationDelegate?.notifyProgress(50);
          } else if (state == win.LoadingState.navigationCompleted) {
            _navigationDelegate?.notifyProgress(100);
            _navigationDelegate?.notifyPageFinished(_currentUrl);
          }
        });

        _winController.webMessage.listen((msg) {
          for (final handler in _jsChannels.values) {
            handler(JavaScriptMessage(message: msg.toString()));
          }
        });

        if (_currentUrl.isNotEmpty && _currentUrl != 'about:blank') {
          await _winController.loadUrl(_currentUrl);
        }
      } catch (_) {
        if (!_initCompleter.isCompleted) {
          _initCompleter.complete();
        }
      }
    } else {
      if (!_initCompleter.isCompleted) {
        _initCompleter.complete();
      }
    }
  }

  @override
  Future<void> loadFile(String absoluteFilePath) async {
    _currentUrl = absoluteFilePath;
    await _initCompleter.future;
    if (_winController.value.isInitialized) {
      await _winController.loadUrl(Uri.file(absoluteFilePath).toString());
    }
  }

  @override
  Future<void> loadFlutterAsset(String key) async {
    _currentUrl = key;
  }

  @override
  Future<void> loadHtmlString(String html, {String? baseUrl}) async {
    _currentUrl = baseUrl ?? 'about:blank';
    await _initCompleter.future;
    if (_winController.value.isInitialized) {
      await _winController.loadStringContent(html);
    }
  }

  @override
  Future<void> loadRequest(LoadRequestParams params) async {
    final url = params.uri.toString();
    _currentUrl = url;
    _navigationDelegate?.notifyPageStarted(url);

    await _initCompleter.future;

    if (!kIsWeb &&
        defaultTargetPlatform == TargetPlatform.windows &&
        _winController.value.isInitialized) {
      await _winController.loadUrl(url);
    } else {
      _navigationDelegate?.notifyProgress(100);
      _navigationDelegate?.notifyPageFinished(url);
    }
  }

  @override
  Future<String?> currentUrl() async => _currentUrl;

  @override
  Future<bool> canGoBack() async {
    await _initCompleter.future;
    return _winController.value.isInitialized;
  }

  @override
  Future<bool> canGoForward() async {
    await _initCompleter.future;
    return _winController.value.isInitialized;
  }

  @override
  Future<void> goBack() async {
    await _initCompleter.future;
    if (_winController.value.isInitialized) {
      await _winController.goBack();
    }
  }

  @override
  Future<void> goForward() async {
    await _initCompleter.future;
    if (_winController.value.isInitialized) {
      await _winController.goForward();
    }
  }

  @override
  Future<void> reload() async {
    await _initCompleter.future;
    if (_winController.value.isInitialized) {
      await _winController.reload();
    }
  }

  @override
  Future<void> clearCache() async {
    await _initCompleter.future;
    if (_winController.value.isInitialized) {
      await _winController.clearCache();
    }
  }

  @override
  Future<void> clearLocalStorage() async {
    await _initCompleter.future;
    if (_winController.value.isInitialized) {
      await _winController.executeScript('window.localStorage.clear(); window.sessionStorage.clear();');
    }
  }

  @override
  Future<void> setJavaScriptMode(JavaScriptMode javaScriptMode) async {}

  @override
  Future<void> setUserAgent(String? userAgent) async {}

  @override
  Future<void> addJavaScriptChannel(
    JavaScriptChannelParams javaScriptChannelParams,
  ) async {
    _jsChannels[javaScriptChannelParams.name] =
        javaScriptChannelParams.onMessageReceived;
  }

  @override
  Future<void> removeJavaScriptChannel(String javaScriptChannelName) async {
    _jsChannels.remove(javaScriptChannelName);
  }

  @override
  Future<void> runJavaScript(String javaScript) async {
    await _initCompleter.future;
    if (_winController.value.isInitialized) {
      await _winController.executeScript(javaScript);
    }
  }

  @override
  Future<Object> runJavaScriptReturningResult(String javaScript) async {
    await _initCompleter.future;
    if (_winController.value.isInitialized) {
      final res = await _winController.executeScript(javaScript);
      return res ?? '';
    }
    return '';
  }

  @override
  Future<void> setPlatformNavigationDelegate(
    PlatformNavigationDelegate handler,
  ) async {
    if (handler is DesktopPlatformNavigationDelegate) {
      _navigationDelegate = handler;
    }
  }

  @override
  Future<String?> getTitle() async {
    await _initCompleter.future;
    if (_winController.value.isInitialized) {
      final title = await _winController.executeScript('document.title');
      if (title != null && title is String) {
        if (title.startsWith('"') && title.endsWith('"') && title.length >= 2) {
          return title.substring(1, title.length - 1);
        }
        return title;
      }
    }
    return '';
  }

  @override
  Future<void> scrollTo(int x, int y) async {
    await _initCompleter.future;
    if (_winController.value.isInitialized) {
      await _winController.executeScript('window.scrollTo({ left: $x, top: $y, behavior: "instant" });');
    }
  }

  @override
  Future<void> scrollBy(int x, int y) async {
    await _initCompleter.future;
    if (_winController.value.isInitialized) {
      await _winController.executeScript('window.scrollBy({ left: $x, top: $y, behavior: "instant" });');
    }
  }

  @override
  Future<Offset> getScrollPosition() async {
    await _initCompleter.future;
    if (_winController.value.isInitialized) {
      final res = await _winController.executeScript('JSON.stringify({ x: Math.round(window.scrollX || window.pageXOffset || 0), y: Math.round(window.scrollY || window.pageYOffset || 0) });');
      if (res != null && res.isNotEmpty) {
        try {
          final map = jsonDecode(res);
          return Offset((map['x'] as num).toDouble(), (map['y'] as num).toDouble());
        } catch (_) {}
      }
    }
    return Offset.zero;
  }

  @override
  Future<void> setBackgroundColor(Color color) async {
    await _initCompleter.future;
    if (_winController.value.isInitialized) {
      await _winController.setBackgroundColor(color);
    }
  }
}

/// Desktop implementation of [PlatformNavigationDelegate].
class DesktopPlatformNavigationDelegate extends PlatformNavigationDelegate {
  /// Constructs a [DesktopPlatformNavigationDelegate].
  DesktopPlatformNavigationDelegate(super.params) : super.implementation();

  PageEventCallback? _onPageStarted;
  PageEventCallback? _onPageFinished;
  ProgressCallback? _onProgress;
  UrlChangeCallback? _onUrlChange;

  void notifyPageStarted(String url) => _onPageStarted?.call(url);
  void notifyPageFinished(String url) => _onPageFinished?.call(url);
  void notifyProgress(int progress) => _onProgress?.call(progress);
  void notifyUrlChanged(String url) =>
      _onUrlChange?.call(UrlChange(url: url));

  @override
  Future<void> setOnNavigationRequest(
    NavigationRequestCallback onNavigationRequest,
  ) async {}

  @override
  Future<void> setOnPageStarted(PageEventCallback onPageStarted) async {
    _onPageStarted = onPageStarted;
  }

  @override
  Future<void> setOnPageFinished(PageEventCallback onPageFinished) async {
    _onPageFinished = onPageFinished;
  }

  @override
  Future<void> setOnProgress(ProgressCallback onProgress) async {
    _onProgress = onProgress;
  }

  @override
  Future<void> setOnWebResourceError(
    WebResourceErrorCallback onWebResourceError,
  ) async {}

  @override
  Future<void> setOnUrlChange(UrlChangeCallback onUrlChange) async {
    _onUrlChange = onUrlChange;
  }

  @override
  Future<void> setOnHttpAuthRequest(
    HttpAuthRequestCallback onHttpAuthRequest,
  ) async {}
}

/// Desktop implementation of [PlatformWebViewWidget].
class DesktopPlatformWebViewWidget extends PlatformWebViewWidget {
  /// Constructs a [DesktopPlatformWebViewWidget].
  DesktopPlatformWebViewWidget(super.params) : super.implementation();

  @override
  Widget build(BuildContext context) {
    final controller = params.controller;
    if (controller is DesktopPlatformWebViewController &&
        !kIsWeb &&
        defaultTargetPlatform == TargetPlatform.windows) {
      final winCtrl = controller.windowsController;
      if (winCtrl != null) {
        return ValueListenableBuilder<win.WebviewValue>(
          valueListenable: winCtrl,
          builder: (context, value, child) {
            if (value.isInitialized) {
              return Listener(
                onPointerSignal: (signal) {
                  if (signal is PointerScrollEvent) {
                    final dx = signal.scrollDelta.dx;
                    final dy = signal.scrollDelta.dy;
                    final x = signal.localPosition.dx;
                    final y = signal.localPosition.dy;
                    winCtrl.executeScript('''
                      (function() {
                        var el = document.elementFromPoint($x, $y);
                        while (el && el !== document.documentElement && el !== document.body) {
                          var style = window.getComputedStyle(el);
                          var overflowY = style.overflowY;
                          var overflowX = style.overflowX;
                          var canScrollY = (overflowY === 'auto' || overflowY === 'scroll') && (el.scrollHeight > el.clientHeight);
                          var canScrollX = (overflowX === 'auto' || overflowX === 'scroll') && (el.scrollWidth > el.clientWidth);
                          if (canScrollY || canScrollX) {
                            el.scrollBy({ left: $dx, top: $dy, behavior: 'instant' });
                            return;
                          }
                          el = el.parentElement;
                        }
                        window.scrollBy({ left: $dx, top: $dy, behavior: 'instant' });
                      })();
                    ''');
                  }
                },
                child: win.Webview(
                  winCtrl,
                  permissionRequested: (url, kind, isUser) async =>
                      win.WebviewPermissionDecision.allow,
                ),
              );
            }
            return const SizedBox.expand();
          },
        );
      }
    }
    return const SizedBox.expand();
  }
}

/// Desktop implementation of [PlatformWebViewCookieManager].
class DesktopPlatformWebViewCookieManager extends PlatformWebViewCookieManager {
  /// Constructs a [DesktopPlatformWebViewCookieManager].
  DesktopPlatformWebViewCookieManager(super.params) : super.implementation();

  @override
  Future<bool> clearCookies() async => true;

  @override
  Future<bool> setCookie(WebViewCookie cookie) async => true;
}
