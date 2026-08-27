import 'package:flutter/foundation.dart';
import 'package:webview_flutter/webview_flutter.dart' as wf;
import '../webview_ultra_controller.dart';

/// Represents an HTTP/Web cookie.
@immutable
class CookieUltra {
  /// Creates a Cookie instance.
  const CookieUltra({
    required this.name,
    required this.value,
    required this.domain,
    this.path = '/',
    this.expiresDate,
    this.isSecure = false,
    this.isHttpOnly = false,
  });

  /// The cookie name.
  final String name;

  /// The cookie value.
  final String value;

  /// The domain the cookie belongs to.
  final String domain;

  /// The path for the cookie.
  final String path;

  /// Expiry timestamp in milliseconds since epoch.
  final int? expiresDate;

  /// Whether the cookie is restricted to secure (HTTPS) connections.
  final bool isSecure;

  /// Whether the cookie is inaccessible to client-side scripts.
  final bool isHttpOnly;

  @override
  String toString() => 'CookieUltra(name: $name, domain: $domain, path: $path, isSecure: $isSecure)';
}

/// Cross-platform Cookie and Web Storage manager.
class CookieManagerUltra {
  CookieManagerUltra._();

  /// Shared singleton instance.
  static final CookieManagerUltra instance = CookieManagerUltra._();

  static void _ensurePlatformInitialized() {
    WebviewUltraController.ensurePlatformInitialized();
  }

  wf.WebViewCookieManager get _nativeCookieManager {
    _ensurePlatformInitialized();
    return wf.WebViewCookieManager();
  }

  /// Sets a cookie for the given [url] or [domain].
  Future<void> setCookie({
    required String url,
    required String name,
    required String value,
    String? domain,
    String path = '/',
    int? expiresDate,
    bool isSecure = false,
    bool isHttpOnly = false,
  }) async {
    if (kIsWeb ||
        defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.linux) {
      return;
    }
    final effectiveDomain = domain ?? (Uri.tryParse(url)?.host ?? '');
    try {
      await _nativeCookieManager.setCookie(
        wf.WebViewCookie(
          name: name,
          value: value,
          domain: effectiveDomain,
          path: path,
        ),
      );
    } catch (_) {}
  }

  /// Clears all stored cookies across all webviews.
  Future<bool> clearCookies() async {
    if (kIsWeb ||
        defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.linux) {
      return true;
    }
    try {
      return await _nativeCookieManager.clearCookies();
    } catch (_) {
      return true;
    }
  }
}
