import 'dart:async';
import 'package:flutter/foundation.dart';
import '../content_blocker/content_blocker.dart';
import '../scripts/javascript_bridge.dart';
import '../scripts/user_script.dart';
import '../types/models.dart';
import '../webview_ultra_controller.dart';

/// Runs a WebView instance completely off-screen / headless in the background without UI.
/// Useful for web scraping, prefetching, authentication token extraction, and background tasks.
class HeadlessWebviewUltra {
  /// Creates a [HeadlessWebviewUltra] instance.
  HeadlessWebviewUltra({
    this.initialUrl,
    this.initialData,
    this.settings = const WebviewSettings(),
    this.contentBlockers = const <ContentBlocker>[],
    this.userScripts = const <UserScript>[],
    this.onPageStarted,
    this.onPageFinished,
    this.onProgress,
    this.onWebResourceError,
  }) {
    _controller = WebviewUltraController(
      settings: settings,
      contentBlockers: contentBlockers,
      userScripts: userScripts,
      onPageStarted: onPageStarted,
      onPageFinished: onPageFinished,
      onProgress: onProgress,
      onWebResourceError: onWebResourceError,
    );
  }

  /// Initial URL to load when [run] is called.
  final String? initialUrl;

  /// Initial raw HTML data to load when [run] is called.
  final String? initialData;

  /// Webview configuration settings.
  final WebviewSettings settings;

  /// Active content blocker rules.
  final List<ContentBlocker> contentBlockers;

  /// User scripts to inject.
  final List<UserScript> userScripts;

  /// Callback when page loading starts.
  final ValueChanged<String>? onPageStarted;

  /// Callback when page loading completes.
  final ValueChanged<String>? onPageFinished;

  /// Callback when loading progress updates.
  final ValueChanged<double>? onProgress;

  /// Callback on resource load error.
  final ValueChanged<WebviewResourceError>? onWebResourceError;

  late final WebviewUltraController _controller;
  bool _isRunning = false;

  /// The underlying controller managing the headless webview.
  WebviewUltraController get controller => _controller;

  /// Whether the headless webview is currently running.
  bool get isRunning => _isRunning;

  /// Runs the headless webview instance and initiates page loading.
  Future<void> run() async {
    if (_isRunning) return;
    _isRunning = true;

    if (initialUrl != null) {
      await _controller.loadUrl(initialUrl!);
    } else if (initialData != null) {
      await _controller.loadHtmlString(initialData!);
    }
  }

  /// Evaluates JavaScript code inside the headless webview and returns result.
  Future<Object> evaluateJavascript(String code) async {
    return _controller.runJavaScriptReturningResult(code);
  }

  /// Registers a typed JavaScript RPC handler.
  void addJavaScriptHandler({
    required String handlerName,
    required JavaScriptHandlerCallback callback,
  }) {
    _controller.addJavaScriptHandler(handlerName: handlerName, callback: callback);
  }

  /// Disposes and cleans up the headless webview instance.
  void dispose() {
    if (_isRunning) {
      _controller.dispose();
      _isRunning = false;
    }
  }
}
