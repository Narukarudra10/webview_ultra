import 'package:flutter/widgets.dart';
import '../types/models.dart';
import '../webview_ultra_controller.dart';

/// Builder widget that rebuilds ONLY when WebView loading progress changes.
class WebviewProgressBuilder extends StatelessWidget {
  /// Constructs a [WebviewProgressBuilder].
  const WebviewProgressBuilder({
    super.key,
    required this.controller,
    required this.builder,
    this.child,
  });

  /// The WebView controller.
  final WebviewUltraController controller;

  /// Builder callback receiving the progress value (0.0 to 1.0).
  final ValueWidgetBuilder<double> builder;

  /// Optional child subtree for optimization.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<double>(
      valueListenable: controller.progressNotifier,
      builder: builder,
      child: child,
    );
  }
}

/// Builder widget that rebuilds ONLY when current URL changes.
class WebviewUrlBuilder extends StatelessWidget {
  /// Constructs a [WebviewUrlBuilder].
  const WebviewUrlBuilder({
    super.key,
    required this.controller,
    required this.builder,
    this.child,
  });

  /// The WebView controller.
  final WebviewUltraController controller;

  /// Builder callback receiving current Uri.
  final ValueWidgetBuilder<Uri?> builder;

  /// Optional child subtree for optimization.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Uri?>(
      valueListenable: controller.urlNotifier,
      builder: builder,
      child: child,
    );
  }
}

/// Builder widget that rebuilds ONLY when page title changes.
class WebviewTitleBuilder extends StatelessWidget {
  /// Constructs a [WebviewTitleBuilder].
  const WebviewTitleBuilder({
    super.key,
    required this.controller,
    required this.builder,
    this.child,
  });

  /// The WebView controller.
  final WebviewUltraController controller;

  /// Builder callback receiving title string.
  final ValueWidgetBuilder<String> builder;

  /// Optional child subtree for optimization.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: controller.titleNotifier,
      builder: builder,
      child: child,
    );
  }
}

/// Builder widget that rebuilds ONLY when navigation history state changes.
class WebviewHistoryBuilder extends StatelessWidget {
  /// Constructs a [WebviewHistoryBuilder].
  const WebviewHistoryBuilder({
    super.key,
    required this.controller,
    required this.builder,
    this.child,
  });

  /// The WebView controller.
  final WebviewUltraController controller;

  /// Builder callback receiving [WebviewHistoryState].
  final ValueWidgetBuilder<WebviewHistoryState> builder;

  /// Optional child subtree for optimization.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<WebviewHistoryState>(
      valueListenable: controller.historyNotifier,
      builder: builder,
      child: child,
    );
  }
}

/// Builder widget that rebuilds ONLY when overall composite state changes.
class WebviewStateBuilder extends StatelessWidget {
  /// Constructs a [WebviewStateBuilder].
  const WebviewStateBuilder({
    super.key,
    required this.controller,
    required this.builder,
    this.child,
  });

  /// The WebView controller.
  final WebviewUltraController controller;

  /// Builder callback receiving [WebviewState].
  final ValueWidgetBuilder<WebviewState> builder;

  /// Optional child subtree for optimization.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<WebviewState>(
      valueListenable: controller.stateNotifier,
      builder: builder,
      child: child,
    );
  }
}
