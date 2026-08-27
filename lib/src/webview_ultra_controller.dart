import 'dart:async';
import 'dart:convert';
import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:webview_flutter/webview_flutter.dart' as wf;
import 'package:webview_flutter_android/webview_flutter_android.dart' as wfa;
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart' as wfw;

import 'content_blocker/content_blocker.dart';
import 'desktop/desktop_webview_platform.dart';
import 'scripts/javascript_bridge.dart';
import 'scripts/user_script.dart';
import 'types/models.dart';
import 'utils/find_interaction_controller.dart';

/// Controller providing a full-featured, ergonomic interface for controlling a [WebviewUltra] instance.
class WebviewUltraController extends ChangeNotifier {
  /// Creates a [WebviewUltraController] with optional [settings] and [contentBlockers].
  WebviewUltraController({
    this.settings = const WebviewSettings(),
    this.contentBlockers = const <ContentBlocker>[],
    this.userScripts = const <UserScript>[],
    this.onPageStarted,
    this.onPageFinished,
    this.onProgress,
    this.onWebResourceError,
    this.onNavigationRequest,
    this.onDownloadStart,
    this.onJsAlert,
    this.onJsConfirm,
    this.onJsPrompt,
  }) {
    _bridge = JavaScriptBridge();
    _findController = FindInteractionController(
      evaluateJavascript: (script) async {
        final res = await runJavaScriptReturningResult(script);
        return res.toString();
      },
    );
    _initializeCore();
  }

  /// Active settings for the controller.
  final WebviewSettings settings;

  /// Active content/ad blocker rules.
  final List<ContentBlocker> contentBlockers;

  /// User scripts to inject.
  final List<UserScript> userScripts;

  /// Callback when page loading begins.
  final ValueChanged<String>? onPageStarted;

  /// Callback when page loading finishes.
  final ValueChanged<String>? onPageFinished;

  /// Callback when page loading progress updates (0.0 to 1.0).
  final ValueChanged<double>? onProgress;

  /// Callback when a web resource fails to load.
  final ValueChanged<WebviewResourceError>? onWebResourceError;

  /// Callback to inspect and allow/prevent navigation requests.
  final FutureOr<WebviewNavigationDecision> Function(WebviewNavigationRequest request)?
      onNavigationRequest;

  /// Callback when a file download is triggered.
  final void Function(String url, String? userAgent, String? contentDisposition, String? mimetype)?
      onDownloadStart;

  /// Callback when JavaScript calls `alert()`.
  final Future<void> Function(String message)? onJsAlert;

  /// Callback when JavaScript calls `confirm()`. Returns boolean result.
  final Future<bool> Function(String message)? onJsConfirm;

  /// Callback when JavaScript calls `prompt()`. Returns entered string or null.
  final Future<String?> Function(String message, String? defaultValue)? onJsPrompt;

  // ---------------------------------------------------------------------------
  // Reactive ValueNotifiers
  // ---------------------------------------------------------------------------

  /// Fine-grained notifier for page loading progress (0.0 to 1.0).
  final ValueNotifier<double> progressNotifier = ValueNotifier<double>(0.0);

  /// Fine-grained notifier for current page URL.
  final ValueNotifier<Uri?> urlNotifier = ValueNotifier<Uri?>(null);

  /// Fine-grained notifier for page title.
  final ValueNotifier<String> titleNotifier = ValueNotifier<String>('');

  /// Fine-grained notifier for loading state.
  final ValueNotifier<bool> loadingNotifier = ValueNotifier<bool>(false);

  /// Fine-grained notifier for navigation history state (canGoBack, canGoForward).
  final ValueNotifier<WebviewHistoryState> historyNotifier =
      ValueNotifier<WebviewHistoryState>(const WebviewHistoryState());

  /// Fine-grained notifier for last error.
  final ValueNotifier<WebviewResourceError?> errorNotifier =
      ValueNotifier<WebviewResourceError?>(null);

  /// Overall composite state notifier.
  final ValueNotifier<WebviewState> stateNotifier =
      ValueNotifier<WebviewState>(const WebviewState());

  // ---------------------------------------------------------------------------
  // Core Platform Engine
  // ---------------------------------------------------------------------------

  late final wf.WebViewController _coreController;
  late final JavaScriptBridge _bridge;
  late final FindInteractionController _findController;

  /// Underlying official WebViewController instance.
  wf.WebViewController get core => _coreController;

  /// Find-on-page text searching and highlighting controller.
  FindInteractionController get findController => _findController;

  /// Current progress (0.0 to 1.0).
  double get progress => progressNotifier.value;

  /// Current URL.
  Uri? get url => urlNotifier.value;

  /// Current page title.
  String get title => titleNotifier.value;

  /// Whether the page is currently loading.
  bool get isLoading => loadingNotifier.value;

  /// Current history state.
  WebviewHistoryState get historyState => historyNotifier.value;

  /// Whether navigating back is available.
  bool get canGoBack => historyNotifier.value.canGoBack;

  /// Whether navigating forward is available.
  bool get canGoForward => historyNotifier.value.canGoForward;

  /// Ensures the underlying WebViewPlatform instance is registered before use.
  static void ensurePlatformInitialized() {
    if (wf.WebViewPlatform.instance == null) {
      if (!kIsWeb) {
        if (defaultTargetPlatform == TargetPlatform.android) {
          wfa.AndroidWebViewPlatform.registerWith();
        } else if (defaultTargetPlatform == TargetPlatform.iOS ||
            defaultTargetPlatform == TargetPlatform.macOS) {
          wfw.WebKitWebViewPlatform.registerWith();
        } else {
          DesktopWebViewPlatform.registerWith();
        }
      } else {
        DesktopWebViewPlatform.registerWith();
      }
    }
  }

  void _initializeCore() {
    ensurePlatformInitialized();

    late final wf.PlatformWebViewControllerCreationParams params;

    if (wf.WebViewPlatform.instance is wfw.WebKitWebViewPlatform) {
      params = wfw.WebKitWebViewControllerCreationParams(
        allowsInlineMediaPlayback: settings.allowsInlineMediaPlayback,
      );
    } else if (wf.WebViewPlatform.instance is wfa.AndroidWebViewPlatform) {
      params = wfa.AndroidWebViewControllerCreationParams();
    } else {
      params = const wf.PlatformWebViewControllerCreationParams();
    }

    _coreController = wf.WebViewController.fromPlatformCreationParams(params);

    _coreController
      ..setJavaScriptMode(
        settings.javascriptEnabled ? wf.JavaScriptMode.unrestricted : wf.JavaScriptMode.disabled,
      )
      ..setNavigationDelegate(
        wf.NavigationDelegate(
          onPageStarted: _handlePageStarted,
          onPageFinished: _handlePageFinished,
          onProgress: _handleProgress,
          onWebResourceError: _handleWebResourceError,
          onNavigationRequest: _handleNavigationRequest,
        ),
      );

    // Setup User-Agent
    if (settings.userAgent != null) {
      _coreController.setUserAgent(settings.userAgent);
    }

    // Setup Background Color
    if (settings.transparentBackground) {
      _coreController.setBackgroundColor(const Color(0x00000000));
    }

    // Setup Typed JS Bridge channel
    _coreController.addJavaScriptChannel(
      JavaScriptBridge.channelName,
      onMessageReceived: (message) {
        _bridge.handleIncomingMessage(
          message.message,
          (script) => _coreController.runJavaScript(script),
        );
      },
    );

    // Platform Specific Extensions
    _configureAndroid();
    _configureIOS();
  }

  void _configureAndroid() {
    final platform = _coreController.platform;
    if (platform is wfa.AndroidWebViewController) {
      platform.setMediaPlaybackRequiresUserGesture(settings.mediaPlaybackRequiresUserGesture);
      
      // Auto File Chooser
      platform.setOnShowFileSelector((params) async {
        return <String>[];
      });

      // Permission requests (Camera, Mic, Geolocation)
      if (settings.geolocationEnabled) {
        platform.setGeolocationPermissionsPromptCallbacks(
          onShowPrompt: (request) async => const wfa.GeolocationPermissionsResponse(
            allow: true,
            retain: true,
          ),
        );
      }

      // Dialog Interceptions
      platform.setOnJavaScriptAlertDialog((request) async {
        if (onJsAlert != null) {
          await onJsAlert!(request.message);
        }
      });

      platform.setOnJavaScriptConfirmDialog((request) async {
        if (onJsConfirm != null) {
          return await onJsConfirm!(request.message);
        }
        return false;
      });

      platform.setOnJavaScriptTextInputDialog((request) async {
        if (onJsPrompt != null) {
          final result = await onJsPrompt!(request.message, request.defaultText);
          return result ?? request.defaultText ?? '';
        }
        return request.defaultText ?? '';
      });
    }
  }

  void _configureIOS() {
    final platform = _coreController.platform;
    if (platform is wfw.WebKitWebViewController) {
      platform.setAllowsBackForwardNavigationGestures(settings.allowsBackForwardNavigationGestures);
    }
  }

  // ---------------------------------------------------------------------------
  // Internal Event Handlers
  // ---------------------------------------------------------------------------

  void _handlePageStarted(String urlString) {
    final uri = Uri.tryParse(urlString);
    urlNotifier.value = uri;
    loadingNotifier.value = true;
    errorNotifier.value = null;
    _updateCompositeState();

    // Inject Bridge script and start user scripts
    _coreController.runJavaScript(JavaScriptBridge.bridgeInjectionScript);
    for (final script in userScripts) {
      if (script.injectionTime == UserScriptInjectionTime.atDocumentStart) {
        _coreController.runJavaScript(script.source);
      }
    }

    onPageStarted?.call(urlString);
  }

  Future<void> _handlePageFinished(String urlString) async {
    final uri = Uri.tryParse(urlString);
    urlNotifier.value = uri;
    loadingNotifier.value = false;
    progressNotifier.value = 1.0;

    // Fetch page title
    try {
      final fetchedTitle = await _coreController.getTitle();
      if (fetchedTitle != null) {
        titleNotifier.value = fetchedTitle;
      }
    } catch (_) {}

    // Inject end user scripts
    for (final script in userScripts) {
      if (script.injectionTime == UserScriptInjectionTime.atDocumentEnd) {
        _coreController.runJavaScript(script.source);
      }
    }

    await _updateHistoryState();
    _updateCompositeState();
    onPageFinished?.call(urlString);
  }

  void _handleProgress(int progressVal) {
    final double normalized = (progressVal / 100.0).clamp(0.0, 1.0);
    progressNotifier.value = normalized;
    if (normalized < 1.0) {
      loadingNotifier.value = true;
    }
    _updateCompositeState();
    onProgress?.call(normalized);
  }

  void _handleWebResourceError(wf.WebResourceError error) {
    final isMain = error.isForMainFrame ?? false;
    final resError = WebviewResourceError(
      errorCode: error.errorCode,
      description: error.description,
      errorType: error.errorType?.toString(),
      failingUrl: error.url,
      isForMainFrame: isMain,
    );
    if (isMain) {
      errorNotifier.value = resError;
      _updateCompositeState();
    }
    onWebResourceError?.call(resError);
  }

  Future<wf.NavigationDecision> _handleNavigationRequest(wf.NavigationRequest request) async {
    // 1. Content Blocker evaluation
    for (final blocker in contentBlockers) {
      if (blocker.trigger.matches(request.url)) {
        if (blocker.action.type == ContentBlockerActionType.block) {
          return wf.NavigationDecision.prevent;
        }
      }
    }

    // 2. User callback evaluation
    if (onNavigationRequest != null) {
      final req = WebviewNavigationRequest(
        url: request.url,
        isMainFrame: request.isMainFrame,
      );
      final decision = await onNavigationRequest!(req);
      if (decision == WebviewNavigationDecision.prevent) {
        return wf.NavigationDecision.prevent;
      }
    }

    return wf.NavigationDecision.navigate;
  }

  Future<void> _updateHistoryState() async {
    final back = await _coreController.canGoBack();
    final forward = await _coreController.canGoForward();
    historyNotifier.value = WebviewHistoryState(canGoBack: back, canGoForward: forward);
  }

  void _updateCompositeState() {
    stateNotifier.value = WebviewState(
      url: urlNotifier.value,
      title: titleNotifier.value,
      progress: progressNotifier.value,
      isLoading: loadingNotifier.value,
      history: historyNotifier.value,
      error: errorNotifier.value,
    );
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Public Control API
  // ---------------------------------------------------------------------------

  /// Loads a [url] with optional [headers].
  Future<void> loadUrl(String url, {Map<String, String>? headers}) async {
    final uri = Uri.parse(url);
    await loadRequest(uri, headers: headers);
  }

  /// Loads a given [uri] request.
  Future<void> loadRequest(
    Uri uri, {
    Map<String, String>? headers,
    wf.LoadRequestMethod method = wf.LoadRequestMethod.get,
    Uint8List? body,
  }) async {
    errorNotifier.value = null;
    await _coreController.loadRequest(
      uri,
      headers: headers ?? settings.customHeaders,
      method: method,
      body: body,
    );
  }

  /// Loads raw HTML string.
  Future<void> loadHtmlString(String html, {String? baseUrl}) async {
    await _coreController.loadHtmlString(html, baseUrl: baseUrl);
  }

  /// Loads a Flutter asset bundled in the app.
  Future<void> loadFlutterAsset(String assetPath) async {
    await _coreController.loadFlutterAsset(assetPath);
  }

  /// Reloads the current page.
  Future<void> reload() async {
    await _coreController.reload();
  }

  /// Navigates back in history.
  Future<void> goBack() async {
    if (await _coreController.canGoBack()) {
      await _coreController.goBack();
      await _updateHistoryState();
    }
  }

  /// Navigates forward in history.
  Future<void> goForward() async {
    if (await _coreController.canGoForward()) {
      await _coreController.goForward();
      await _updateHistoryState();
    }
  }

  /// Clears web view cache.
  Future<void> clearCache() async {
    await _coreController.clearCache();
  }

  /// Clears local storage data.
  Future<void> clearLocalStorage() async {
    await _coreController.clearLocalStorage();
  }

  /// Evaluates JavaScript code.
  Future<void> runJavaScript(String javascript) async {
    await _coreController.runJavaScript(javascript);
  }

  /// Evaluates JavaScript and returns result.
  Future<Object> runJavaScriptReturningResult(String javascript) async {
    return await _coreController.runJavaScriptReturningResult(javascript);
  }

  /// Registers a typed JavaScript RPC handler.
  void addJavaScriptHandler({
    required String handlerName,
    required JavaScriptHandlerCallback callback,
  }) {
    _bridge.addHandler(handlerName, callback);
  }

  /// Removes a registered JavaScript RPC handler.
  void removeJavaScriptHandler({required String handlerName}) {
    _bridge.removeHandler(handlerName);
  }

  /// Calls a JavaScript function with typed arguments and returns the result.
  Future<dynamic> callJavaScript({
    required String functionName,
    List<dynamic> args = const <dynamic>[],
  }) async {
    final argsJson = jsonEncode(args);
    final script = '$functionName.apply(null, $argsJson);';
    final result = await runJavaScriptReturningResult(script);
    try {
      if (result is String) {
        return jsonDecode(result);
      }
    } catch (_) {}
    return result;
  }

  /// Scrolls the WebView to the specified (x, y) offset.
  Future<void> scrollTo(int x, int y) async {
    await _coreController.scrollTo(x, y);
  }

  /// Scrolls the WebView by the specified (x, y) delta.
  Future<void> scrollBy(int x, int y) async {
    await _coreController.scrollBy(x, y);
  }

  @override
  void dispose() {
    _bridge.clearHandlers();
    progressNotifier.dispose();
    urlNotifier.dispose();
    titleNotifier.dispose();
    loadingNotifier.dispose();
    historyNotifier.dispose();
    errorNotifier.dispose();
    stateNotifier.dispose();
    super.dispose();
  }
}
