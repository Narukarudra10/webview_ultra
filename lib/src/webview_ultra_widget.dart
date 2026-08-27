import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart' as wf;

import 'content_blocker/content_blocker.dart';
import 'scripts/user_script.dart';
import 'types/models.dart';
import 'webview_ultra_controller.dart';

/// The primary widget for embedding a high-performance, feature-complete WebView in Flutter.
class WebviewUltra extends StatefulWidget {
  /// Ensures the underlying WebViewPlatform instance is registered before use.
  static void ensureInitialized() {
    WebviewUltraController.ensurePlatformInitialized();
  }

  /// Constructs a [WebviewUltra] widget.
  const WebviewUltra({
    super.key,
    this.controller,
    this.initialUrl,
    this.initialHtml,
    this.initialAsset,
    this.settings = const WebviewSettings(),
    this.contentBlockers = const <ContentBlocker>[],
    this.userScripts = const <UserScript>[],
    this.onPageStarted,
    this.onPageFinished,
    this.onProgress,
    this.onWebResourceError,
    this.onNavigationRequest,
    this.placeholder,
    this.errorBuilder,
    this.showProgressBar = true,
    this.progressBarColor,
    this.pullToRefresh = false,
  });

  /// Optional pre-created controller. If not provided, an internal controller is created.
  final WebviewUltraController? controller;

  /// Initial URL string to load.
  final String? initialUrl;

  /// Initial HTML string to load.
  final String? initialHtml;

  /// Initial Flutter asset path to load.
  final String? initialAsset;

  /// Configuration settings for the WebView.
  final WebviewSettings settings;

  /// Content / ad blocker rules.
  final List<ContentBlocker> contentBlockers;

  /// User scripts to inject into the document.
  final List<UserScript> userScripts;

  /// Callback when page begins loading.
  final ValueChanged<String>? onPageStarted;

  /// Callback when page finishes loading.
  final ValueChanged<String>? onPageFinished;

  /// Callback when loading progress updates (0.0 to 1.0).
  final ValueChanged<double>? onProgress;

  /// Callback when a web resource fails to load.
  final ValueChanged<WebviewResourceError>? onWebResourceError;

  /// Callback to intercept and allow/prevent navigation requests.
  final FutureOr<WebviewNavigationDecision> Function(WebviewNavigationRequest request)?
      onNavigationRequest;

  /// Placeholder widget displayed before or while initial page loads.
  final Widget? placeholder;

  /// Custom error builder widget when a resource load fails.
  final Widget Function(BuildContext context, WebviewResourceError error, VoidCallback retry)?
      errorBuilder;

  /// Whether to render a top linear loading progress bar.
  final bool showProgressBar;

  /// Custom color for the progress bar.
  final Color? progressBarColor;

  /// Whether pull-to-refresh reload gesture is enabled.
  final bool pullToRefresh;

  @override
  State<WebviewUltra> createState() => _WebviewUltraState();
}

class _WebviewUltraState extends State<WebviewUltra> {
  late WebviewUltraController _effectiveController;
  bool _isInternalController = false;

  @override
  void initState() {
    super.initState();
    if (widget.controller != null) {
      _effectiveController = widget.controller!;
    } else {
      _isInternalController = true;
      _effectiveController = WebviewUltraController(
        settings: widget.settings,
        contentBlockers: widget.contentBlockers,
        userScripts: widget.userScripts,
        onPageStarted: widget.onPageStarted,
        onPageFinished: widget.onPageFinished,
        onProgress: widget.onProgress,
        onWebResourceError: widget.onWebResourceError,
        onNavigationRequest: widget.onNavigationRequest,
      );
    }

    _loadInitialContent();
  }

  void _loadInitialContent() {
    if (widget.initialUrl != null) {
      _effectiveController.loadUrl(widget.initialUrl!);
    } else if (widget.initialHtml != null) {
      _effectiveController.loadHtmlString(widget.initialHtml!);
    } else if (widget.initialAsset != null) {
      _effectiveController.loadFlutterAsset(widget.initialAsset!);
    }
  }

  @override
  void dispose() {
    if (_isInternalController) {
      _effectiveController.dispose();
    }
    super.dispose();
  }

  Widget _buildWebViewCore() {
    return wf.WebViewWidget(
      controller: _effectiveController.core,
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget content = _buildWebViewCore();

    final isMobile = !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);

    if (widget.pullToRefresh && isMobile) {
      content = RefreshIndicator(
        onRefresh: () async {
          await _effectiveController.reload();
        },
        child: content,
      );
    }

    return Stack(
      children: <Widget>[
        Positioned.fill(child: content),

        // Optional Error Placeholder Overlay
        if (widget.errorBuilder != null)
          ValueListenableBuilder<WebviewResourceError?>(
            valueListenable: _effectiveController.errorNotifier,
            builder: (context, error, child) {
              if (error == null || !error.isForMainFrame) return const SizedBox.shrink();
              return widget.errorBuilder!(
                context,
                error,
                () => _effectiveController.reload(),
              );
            },
          ),

        // Optional Initial Loading Placeholder Overlay
        if (widget.placeholder != null)
          ValueListenableBuilder<bool>(
            valueListenable: _effectiveController.loadingNotifier,
            builder: (context, isLoading, child) {
              if (!isLoading || _effectiveController.progress > 0.8) {
                return const SizedBox.shrink();
              }
              return Positioned.fill(child: widget.placeholder!);
            },
          ),

        // Built-in Top Progress Bar
        if (widget.showProgressBar)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ValueListenableBuilder<double>(
              valueListenable: _effectiveController.progressNotifier,
              builder: (context, progress, child) {
                if (progress >= 1.0 || progress <= 0.0) {
                  return const SizedBox.shrink();
                }
                return LinearProgressIndicator(
                  value: progress,
                  minHeight: 3.0,
                  backgroundColor: Colors.transparent,
                  valueColor: widget.progressBarColor != null
                      ? AlwaysStoppedAnimation<Color>(widget.progressBarColor!)
                      : null,
                );
              },
            ),
          ),
      ],
    );
  }
}
