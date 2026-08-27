import 'package:flutter/foundation.dart';

/// HTTP authentication request received from the web server.
@immutable
class HttpAuthRequest {
  /// Creates an HTTP authentication request representation.
  const HttpAuthRequest({
    required this.host,
    required this.realm,
    this.port,
    this.protocol,
  });

  /// Host requesting authentication.
  final String host;

  /// Realm name specified by the server.
  final String realm;

  /// Port number.
  final int? port;

  /// Protocol scheme.
  final String? protocol;

  @override
  String toString() => 'HttpAuthRequest(host: $host, realm: $realm, port: $port)';
}

/// Response credentials for HTTP authentication.
@immutable
class HttpAuthResponse {
  /// Creates an HTTP auth response.
  const HttpAuthResponse({
    required this.username,
    required this.password,
    this.action = HttpAuthResponseAction.proceed,
  });

  /// Username.
  final String username;

  /// Password.
  final String password;

  /// Action to take.
  final HttpAuthResponseAction action;
}

/// Action to perform for HTTP authentication.
enum HttpAuthResponseAction {
  /// Proceed using the provided credentials.
  proceed,

  /// Cancel authentication challenge.
  cancel,

  /// Use default platform behavior.
  useDefault,
}
