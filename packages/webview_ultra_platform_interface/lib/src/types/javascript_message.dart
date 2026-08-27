import 'package:flutter/foundation.dart';

/// Message received from JavaScript running in the WebView context.
@immutable
class JavaScriptMessage {
  /// Constructs a [JavaScriptMessage].
  const JavaScriptMessage({
    required this.channelName,
    required this.message,
  });

  /// The registered handler channel name.
  final String channelName;

  /// The string message payload.
  final String message;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is JavaScriptMessage &&
        other.channelName == channelName &&
        other.message == message;
  }

  @override
  int get hashCode => Object.hash(channelName, message);

  @override
  String toString() =>
      'JavaScriptMessage(channelName: "$channelName", message: "$message")';
}
