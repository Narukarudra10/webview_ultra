import 'package:flutter/foundation.dart';

/// The injection time for a [UserScript].
enum UserScriptInjectionTime {
  /// Injects the script as soon as the document element is created, but before the document finishes parsing.
  atDocumentStart,

  /// Injects the script after the document finishes parsing, but before other subresources may have finished loading.
  atDocumentEnd,
}

/// Represents a JavaScript script to be injected into the web page.
@immutable
class UserScript {
  /// Creates a [UserScript].
  const UserScript({
    required this.source,
    required this.injectionTime,
    this.forMainFrameOnly = true,
    this.groupName,
  });

  /// The script's source code.
  final String source;

  /// The time at which to inject the script into the document.
  final UserScriptInjectionTime injectionTime;

  /// Whether to inject the script only into the main frame or into all frames.
  final bool forMainFrameOnly;

  /// Optional group name to identify or remove a set of scripts.
  final String? groupName;

  @override
  String toString() =>
      'UserScript(sourceLength: ${source.length}, injectionTime: $injectionTime, forMainFrameOnly: $forMainFrameOnly)';
}
