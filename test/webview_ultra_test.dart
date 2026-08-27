import 'package:flutter_test/flutter_test.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';
import 'package:webview_ultra/webview_ultra.dart';

class MockPlatformWebViewController extends PlatformWebViewController {
  MockPlatformWebViewController(super.params) : super.implementation();

  @override
  Future<void> setJavaScriptMode(JavaScriptMode javaScriptMode) async {}

  @override
  Future<void> setPlatformNavigationDelegate(PlatformNavigationDelegate handler) async {}

  @override
  Future<void> setUserAgent(String? userAgent) async {}

  @override
  Future<void> addJavaScriptChannel(JavaScriptChannelParams javaScriptChannelParams) async {}

  @override
  Future<void> loadRequest(LoadRequestParams params) async {}

  @override
  Future<void> loadHtmlString(String html, {String? baseUrl}) async {}

  @override
  Future<void> reload() async {}

  @override
  Future<bool> canGoBack() async => false;

  @override
  Future<bool> canGoForward() async => false;

  @override
  Future<void> clearCache() async {}

  @override
  Future<void> clearLocalStorage() async {}

  @override
  Future<void> runJavaScript(String javascript) async {}

  @override
  Future<Object> runJavaScriptReturningResult(String javascript) async => 'result';
}

class MockPlatformNavigationDelegate extends PlatformNavigationDelegate {
  MockPlatformNavigationDelegate(super.params) : super.implementation();

  @override
  Future<void> setOnNavigationRequest(NavigationRequestCallback onNavigationRequest) async {}

  @override
  Future<void> setOnPageStarted(void Function(String url) onPageStarted) async {}

  @override
  Future<void> setOnPageFinished(void Function(String url) onPageFinished) async {}

  @override
  Future<void> setOnProgress(void Function(int progress) onProgress) async {}

  @override
  Future<void> setOnWebResourceError(void Function(WebResourceError error) onWebResourceError) async {}
}

class MockWebViewPlatform extends WebViewPlatform {
  @override
  PlatformWebViewController createPlatformWebViewController(
    PlatformWebViewControllerCreationParams params,
  ) {
    return MockPlatformWebViewController(params);
  }

  @override
  PlatformNavigationDelegate createPlatformNavigationDelegate(
    PlatformNavigationDelegateCreationParams params,
  ) {
    return MockPlatformNavigationDelegate(params);
  }

  @override
  PlatformWebViewWidget createPlatformWebViewWidget(
    PlatformWebViewWidgetCreationParams params,
  ) {
    throw UnimplementedError();
  }

  @override
  PlatformWebViewCookieManager createPlatformCookieManager(
    PlatformWebViewCookieManagerCreationParams params,
  ) {
    throw UnimplementedError();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    WebViewPlatform.instance = MockWebViewPlatform();
  });

  group('WebviewUltraController Tests', () {
    test('Initial controller state', () {
      final controller = WebviewUltraController();

      expect(controller.progress, 0.0);
      expect(controller.url, isNull);
      expect(controller.title, isEmpty);
      expect(controller.isLoading, isFalse);
      expect(controller.canGoBack, isFalse);
      expect(controller.canGoForward, isFalse);

      controller.dispose();
    });

    test('Composite state updates', () {
      final controller = WebviewUltraController();

      expect(controller.stateNotifier.value.isLoading, isFalse);
      expect(controller.stateNotifier.value.progress, 0.0);

      controller.dispose();
    });
  });

  group('ContentBlocker Tests', () {
    test('Trigger matches matching URLs', () {
      const blocker = ContentBlocker(
        trigger: ContentBlockerTrigger(
          urlFilter: r'.*google-analytics\.com.*',
        ),
        action: ContentBlockerAction(
          type: ContentBlockerActionType.block,
        ),
      );

      expect(blocker.trigger.matches('https://www.google-analytics.com/analytics.js'), isTrue);
      expect(blocker.trigger.matches('https://flutter.dev'), isFalse);
    });

    test('Trigger respect unlessDomain', () {
      const blocker = ContentBlocker(
        trigger: ContentBlockerTrigger(
          urlFilter: r'.*ads\.example\.com.*',
          unlessDomain: ['trusted.example.com'],
        ),
        action: ContentBlockerAction(
          type: ContentBlockerActionType.block,
        ),
      );

      expect(blocker.trigger.matches('https://ads.example.com/banner.png'), isTrue);
      expect(blocker.trigger.matches('https://trusted.example.com/banner.png'), isFalse);
    });
  });

  group('UserScript Tests', () {
    test('UserScript creation with start and end times', () {
      const scriptStart = UserScript(
        source: 'console.log("start");',
        injectionTime: UserScriptInjectionTime.atDocumentStart,
      );
      const scriptEnd = UserScript(
        source: 'console.log("end");',
        injectionTime: UserScriptInjectionTime.atDocumentEnd,
      );

      expect(scriptStart.injectionTime, UserScriptInjectionTime.atDocumentStart);
      expect(scriptEnd.injectionTime, UserScriptInjectionTime.atDocumentEnd);
      expect(scriptStart.forMainFrameOnly, isTrue);
    });
  });

  group('CookieUltra Models', () {
    test('Cookie creation with attributes', () {
      const cookie = CookieUltra(
        name: 'session_token',
        value: 'abc123xyz',
        domain: 'example.com',
        isSecure: true,
        isHttpOnly: true,
      );

      expect(cookie.name, 'session_token');
      expect(cookie.value, 'abc123xyz');
      expect(cookie.domain, 'example.com');
      expect(cookie.isSecure, isTrue);
      expect(cookie.isHttpOnly, isTrue);
    });
  });
}
