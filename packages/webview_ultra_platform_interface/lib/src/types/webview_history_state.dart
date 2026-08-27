import 'package:flutter/foundation.dart';

/// Immutable model representing the navigation history capabilities of the WebView.
@immutable
class WebviewHistoryState {
  /// Constructs a [WebviewHistoryState].
  const WebviewHistoryState({
    this.canGoBack = false,
    this.canGoForward = false,
  });

  /// Whether the WebView can navigate back in history.
  final bool canGoBack;

  /// Whether the WebView can navigate forward in history.
  final bool canGoForward;

  /// Creates a copy of this state with updated values.
  WebviewHistoryState copyWith({
    bool? canGoBack,
    bool? canGoForward,
  }) {
    return WebviewHistoryState(
      canGoBack: canGoBack ?? this.canGoBack,
      canGoForward: canGoForward ?? this.canGoForward,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WebviewHistoryState &&
        other.canGoBack == canGoBack &&
        other.canGoForward == canGoForward;
  }

  @override
  int get hashCode => Object.hash(canGoBack, canGoForward);

  @override
  String toString() =>
      'WebviewHistoryState(canGoBack: $canGoBack, canGoForward: $canGoForward)';
}
