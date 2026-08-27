import 'dart:async';
import 'javascript_message.dart';
import 'navigation_request.dart';

/// Signature for page load start callbacks.
typedef PageStartedCallback = void Function(String url);

/// Signature for page load finish callbacks.
typedef PageFinishedCallback = void Function(String url);

/// Signature for page loading progress callbacks (progress: 0.0 to 1.0).
typedef ProgressCallback = void Function(double progress);

/// Signature for page title update callbacks.
typedef TitleChangedCallback = void Function(String title);

/// Signature for navigation interception callbacks.
typedef NavigationRequestCallback = FutureOr<WebviewNavigationDecision>
    Function(WebviewNavigationRequest request);

/// Signature for JavaScript channel message callbacks.
typedef JavaScriptMessageCallback = void Function(JavaScriptMessage message);

/// Signature for web error callbacks.
typedef WebErrorCallback = void Function(Object error);

/// Collection of callbacks registered for a WebView instance.
class WebviewPlatformCallbacks {
  /// Constructs a [WebviewPlatformCallbacks].
  const WebviewPlatformCallbacks({
    this.onPageStarted,
    this.onPageFinished,
    this.onProgress,
    this.onTitleChanged,
    this.onNavigationRequest,
    this.onJavaScriptMessage,
    this.onError,
  });

  /// Called when a page load starts.
  final PageStartedCallback? onPageStarted;

  /// Called when a page load finishes.
  final PageFinishedCallback? onPageFinished;

  /// Called as loading progress changes.
  final ProgressCallback? onProgress;

  /// Called when page title updates.
  final TitleChangedCallback? onTitleChanged;

  /// Intercepts navigation requests before execution.
  final NavigationRequestCallback? onNavigationRequest;

  /// Called when a JS channel postMessage occurs.
  final JavaScriptMessageCallback? onJavaScriptMessage;

  /// Called when an error occurs during navigation or script execution.
  final WebErrorCallback? onError;
}
