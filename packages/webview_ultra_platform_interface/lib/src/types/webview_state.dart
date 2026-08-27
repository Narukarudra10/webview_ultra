import 'package:flutter/foundation.dart';
import 'webview_history_state.dart';

/// Immutable snapshot of the WebView state.
@immutable
class WebviewState {
  /// Constructs a [WebviewState].
  const WebviewState({
    this.url,
    this.title = '',
    this.progress = 0.0,
    this.isLoading = false,
    this.historyState = const WebviewHistoryState(),
    this.error,
  });

  /// Current active URL loaded in the WebView.
  final Uri? url;

  /// Current page title.
  final String title;

  /// Page loading progress normalized from 0.0 to 1.0.
  final double progress;

  /// Whether the page is currently loading.
  final bool isLoading;

  /// History state (canGoBack, canGoForward).
  final WebviewHistoryState historyState;

  /// Latest error encountered during navigation, if any.
  final Object? error;

  /// Creates a copy of this state with specified fields replaced.
  WebviewState copyWith({
    Uri? url,
    String? title,
    double? progress,
    bool? isLoading,
    WebviewHistoryState? historyState,
    Object? error,
  }) {
    return WebviewState(
      url: url ?? this.url,
      title: title ?? this.title,
      progress: progress ?? this.progress,
      isLoading: isLoading ?? this.isLoading,
      historyState: historyState ?? this.historyState,
      error: error ?? this.error,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WebviewState &&
        other.url == url &&
        other.title == title &&
        other.progress == progress &&
        other.isLoading == isLoading &&
        other.historyState == historyState &&
        other.error == error;
  }

  @override
  int get hashCode => Object.hash(
        url,
        title,
        progress,
        isLoading,
        historyState,
        error,
      );

  @override
  String toString() {
    return 'WebviewState(url: $url, title: "$title", progress: $progress, isLoading: $isLoading, historyState: $historyState, error: $error)';
  }
}
