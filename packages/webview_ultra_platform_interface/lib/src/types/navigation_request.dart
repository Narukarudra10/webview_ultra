import 'package:flutter/foundation.dart';

/// Navigation decision returned by [NavigationRequestCallback].
enum WebviewNavigationDecision {
  /// Allow the navigation request to proceed.
  navigate,

  /// Block the navigation request.
  prevent,
}

/// Represents a URL navigation request intercepted prior to page loading.
@immutable
class WebviewNavigationRequest {
  /// Constructs a [WebviewNavigationRequest].
  const WebviewNavigationRequest({
    required this.url,
    required this.isMainFrame,
  });

  /// The target URL for navigation.
  final String url;

  /// Whether navigation occurs in the top-level main frame or an iframe.
  final bool isMainFrame;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WebviewNavigationRequest &&
        other.url == url &&
        other.isMainFrame == isMainFrame;
  }

  @override
  int get hashCode => Object.hash(url, isMainFrame);

  @override
  String toString() =>
      'WebviewNavigationRequest(url: "$url", isMainFrame: $isMainFrame)';
}
