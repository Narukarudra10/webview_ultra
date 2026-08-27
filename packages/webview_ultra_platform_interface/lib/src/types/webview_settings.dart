import 'package:flutter/foundation.dart';

/// Configuration options for initializing a WebView.
@immutable
class WebviewSettings {
  /// Constructs a [WebviewSettings].
  const WebviewSettings({
    this.javaScriptEnabled = true,
    this.userAgent,
    this.allowsInlineMediaPlayback = true,
    this.mediaPlaybackRequiresUserGesture = false,
    this.allowFileAccess = false,
    this.clearCache = false,
    this.backgroundColor,
  });

  /// Whether JavaScript execution is enabled in the WebView.
  final bool javaScriptEnabled;

  /// Custom User-Agent header string.
  final String? userAgent;

  /// Whether inline HTML5 media playback is allowed.
  final bool allowsInlineMediaPlayback;

  /// Whether media playback requires user gesture activation.
  final bool mediaPlaybackRequiresUserGesture;

  /// Whether local file access is allowed.
  final bool allowFileAccess;

  /// Whether to clear web cache on load.
  final bool clearCache;

  /// Background color of the webview before content is rendered (in ARGB int format).
  final int? backgroundColor;

  /// Converts settings to a map for platform channel transfer.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'javaScriptEnabled': javaScriptEnabled,
      'userAgent': userAgent,
      'allowsInlineMediaPlayback': allowsInlineMediaPlayback,
      'mediaPlaybackRequiresUserGesture': mediaPlaybackRequiresUserGesture,
      'allowFileAccess': allowFileAccess,
      'clearCache': clearCache,
      'backgroundColor': backgroundColor,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WebviewSettings &&
        other.javaScriptEnabled == javaScriptEnabled &&
        other.userAgent == userAgent &&
        other.allowsInlineMediaPlayback == allowsInlineMediaPlayback &&
        other.mediaPlaybackRequiresUserGesture ==
            mediaPlaybackRequiresUserGesture &&
        other.allowFileAccess == allowFileAccess &&
        other.clearCache == clearCache &&
        other.backgroundColor == backgroundColor;
  }

  @override
  int get hashCode => Object.hash(
        javaScriptEnabled,
        userAgent,
        allowsInlineMediaPlayback,
        mediaPlaybackRequiresUserGesture,
        allowFileAccess,
        clearCache,
        backgroundColor,
      );
}
