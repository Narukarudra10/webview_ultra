import 'package:flutter/foundation.dart';

/// Navigation decision enum matching standard webview control flow.
enum WebviewNavigationDecision {
  /// Prevent navigation from occurring.
  prevent,

  /// Allow navigation to proceed.
  navigate,
}

/// Information describing a navigation request.
@immutable
class WebviewNavigationRequest {
  /// Creates a navigation request description.
  const WebviewNavigationRequest({
    required this.url,
    required this.isMainFrame,
    this.headers = const <String, String>{},
    this.method = 'GET',
  });

  /// Target URL for navigation.
  final String url;

  /// Whether the navigation target is the main frame.
  final bool isMainFrame;

  /// Request HTTP headers.
  final Map<String, String> headers;

  /// HTTP method (e.g. GET, POST).
  final String method;

  @override
  String toString() => 'WebviewNavigationRequest(url: $url, isMainFrame: $isMainFrame, method: $method)';
}

/// Error information when a web resource fails to load.
@immutable
class WebviewResourceError {
  /// Creates a web resource error description.
  const WebviewResourceError({
    required this.errorCode,
    required this.description,
    this.errorType,
    this.failingUrl,
    this.isForMainFrame = true,
  });

  /// Platform specific error code.
  final int errorCode;

  /// Description of the error.
  final String description;

  /// High level error category type.
  final String? errorType;

  /// The URL that failed to load.
  final String? failingUrl;

  /// Whether the failing resource is the main frame document.
  final bool isForMainFrame;

  @override
  String toString() =>
      'WebviewResourceError(code: $errorCode, description: $description, failingUrl: $failingUrl, isForMainFrame: $isForMainFrame)';
}

/// Navigation history state for a WebView instance.
@immutable
class WebviewHistoryState {
  /// Creates a history state.
  const WebviewHistoryState({
    this.canGoBack = false,
    this.canGoForward = false,
  });

  /// Whether going back in history is available.
  final bool canGoBack;

  /// Whether going forward in history is available.
  final bool canGoForward;

  /// Copy with updated values.
  WebviewHistoryState copyWith({bool? canGoBack, bool? canGoForward}) {
    return WebviewHistoryState(
      canGoBack: canGoBack ?? this.canGoBack,
      canGoForward: canGoForward ?? this.canGoForward,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WebviewHistoryState &&
          runtimeType == other.runtimeType &&
          canGoBack == other.canGoBack &&
          canGoForward == other.canGoForward;

  @override
  int get hashCode => Object.hash(canGoBack, canGoForward);

  @override
  String toString() => 'WebviewHistoryState(canGoBack: $canGoBack, canGoForward: $canGoForward)';
}

/// Comprehensive configuration settings for a WebView instance.
@immutable
class WebviewSettings {
  /// Creates WebView settings with modern defaults.
  const WebviewSettings({
    this.javascriptEnabled = true,
    this.domStorageEnabled = true,
    this.databaseEnabled = true,
    this.allowsInlineMediaPlayback = true,
    this.mediaPlaybackRequiresUserGesture = false,
    this.allowsBackForwardNavigationGestures = true,
    this.userAgent,
    this.customHeaders = const <String, String>{},
    this.allowsLinkPreview = true,
    this.supportMultipleWindows = false,
    this.geolocationEnabled = true,
    this.clearCacheOnLoad = false,
    this.transparentBackground = false,
    this.zoomEnabled = true,
    this.mixedContentMode = WebviewMixedContentMode.compatibility,
  });

  /// Whether JavaScript execution is enabled.
  final bool javascriptEnabled;

  /// Whether DOM/Local storage API is enabled.
  final bool domStorageEnabled;

  /// Whether database storage is enabled.
  final bool databaseEnabled;

  /// Whether HTML5 inline video/audio playback is allowed.
  final bool allowsInlineMediaPlayback;

  /// Whether media playback requires explicit user gesture.
  final bool mediaPlaybackRequiresUserGesture;

  /// Whether horizontal swipe gestures trigger back/forward navigation.
  final bool allowsBackForwardNavigationGestures;

  /// Custom User-Agent string.
  final String? userAgent;

  /// Custom HTTP headers to append to requests.
  final Map<String, String> customHeaders;

  /// Whether iOS 3D Touch / Long press link previews are enabled.
  final bool allowsLinkPreview;

  /// Whether multiple windows/popups (`window.open`) are supported.
  final bool supportMultipleWindows;

  /// Whether geolocation API is enabled.
  final bool geolocationEnabled;

  /// Whether to clear cache before loading.
  final bool clearCacheOnLoad;

  /// Whether background is transparent.
  final bool transparentBackground;

  /// Whether pinch-to-zoom is enabled.
  final bool zoomEnabled;

  /// Mixed content security mode for HTTP/HTTPS mixed requests.
  final WebviewMixedContentMode mixedContentMode;
}

/// Mixed content mode enum.
enum WebviewMixedContentMode {
  /// Allows HTTP content on HTTPS pages.
  alwaysAllow,

  /// Strictly blocks HTTP content on HTTPS pages.
  neverAllow,

  /// Standard browser compatibility mode.
  compatibility,
}

/// Composite state representing the full lifecycle status of a WebView.
@immutable
class WebviewState {
  /// Creates a WebView state snapshot.
  const WebviewState({
    this.url,
    this.title = '',
    this.progress = 0.0,
    this.isLoading = false,
    this.history = const WebviewHistoryState(),
    this.error,
  });

  /// Current URL.
  final Uri? url;

  /// Current page title.
  final String title;

  /// Loading progress from 0.0 to 1.0.
  final double progress;

  /// Whether page is currently loading.
  final bool isLoading;

  /// Navigation history state.
  final WebviewHistoryState history;

  /// Last encountered error, if any.
  final WebviewResourceError? error;

  /// Copy with updated values.
  WebviewState copyWith({
    Uri? url,
    String? title,
    double? progress,
    bool? isLoading,
    WebviewHistoryState? history,
    WebviewResourceError? error,
    bool clearError = false,
  }) {
    return WebviewState(
      url: url ?? this.url,
      title: title ?? this.title,
      progress: progress ?? this.progress,
      isLoading: isLoading ?? this.isLoading,
      history: history ?? this.history,
      error: clearError ? null : (error ?? this.error),
    );
  }

  @override
  String toString() =>
      'WebviewState(url: $url, title: $title, progress: $progress, isLoading: $isLoading, canGoBack: ${history.canGoBack})';
}
