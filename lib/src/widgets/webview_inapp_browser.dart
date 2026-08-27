import 'package:flutter/material.dart';
import '../types/models.dart';
import '../webview_ultra_controller.dart';
import '../webview_ultra_widget.dart';

/// Full-featured in-app modal or page browser with native-feel navigation controls.
class InAppBrowserUltra extends StatefulWidget {
  /// Constructs an [InAppBrowserUltra].
  const InAppBrowserUltra({
    super.key,
    required this.initialUrl,
    this.title,
    this.settings = const WebviewSettings(),
    this.appBarColor,
    this.actions = const <Widget>[],
    this.showAddressBar = true,
  });

  /// The initial URL to open.
  final String initialUrl;

  /// Optional static title. If omitted, dynamic page title is displayed.
  final String? title;

  /// Webview configuration settings.
  final WebviewSettings settings;

  /// App bar background color.
  final Color? appBarColor;

  /// Additional action widgets in the app bar.
  final List<Widget> actions;

  /// Whether to show the URL address subtitle.
  final bool showAddressBar;

  /// Opens the [InAppBrowserUltra] as a modal route.
  static Future<T?> open<T>({
    required BuildContext context,
    required String url,
    String? title,
    WebviewSettings settings = const WebviewSettings(),
    Color? appBarColor,
  }) {
    return Navigator.of(context).push<T>(
      MaterialPageRoute<T>(
        builder: (context) => InAppBrowserUltra(
          initialUrl: url,
          title: title,
          settings: settings,
          appBarColor: appBarColor,
        ),
      ),
    );
  }

  @override
  State<InAppBrowserUltra> createState() => _InAppBrowserUltraState();
}

class _InAppBrowserUltraState extends State<InAppBrowserUltra> {
  late final WebviewUltraController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebviewUltraController(settings: widget.settings);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: widget.appBarColor,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ValueListenableBuilder<String>(
              valueListenable: _controller.titleNotifier,
              builder: (context, dynamicTitle, child) {
                return Text(
                  widget.title ?? (dynamicTitle.isNotEmpty ? dynamicTitle : 'Browser'),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                );
              },
            ),
            if (widget.showAddressBar)
              ValueListenableBuilder<Uri?>(
                valueListenable: _controller.urlNotifier,
                builder: (context, uri, child) {
                  return Text(
                    uri?.host ?? widget.initialUrl,
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                    overflow: TextOverflow.ellipsis,
                  );
                },
              ),
          ],
        ),
        actions: <Widget>[
          ValueListenableBuilder<WebviewHistoryState>(
            valueListenable: _controller.historyNotifier,
            builder: (context, history, child) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios, size: 18),
                    onPressed: history.canGoBack ? () => _controller.goBack() : null,
                  ),
                  IconButton(
                    icon: const Icon(Icons.arrow_forward_ios, size: 18),
                    onPressed: history.canGoForward ? () => _controller.goForward() : null,
                  ),
                ],
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _controller.reload(),
          ),
          ...widget.actions,
        ],
      ),
      body: WebviewUltra(
        controller: _controller,
        initialUrl: widget.initialUrl,
        showProgressBar: true,
        pullToRefresh: true,
      ),
    );
  }
}
