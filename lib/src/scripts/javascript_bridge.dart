import 'dart:async';
import 'dart:convert';

/// Callback signature for JavaScript handler registered in Dart.
typedef JavaScriptHandlerCallback = dynamic Function(List<dynamic> args);

/// Internal manager for bidirectional typed RPC communication between JavaScript and Dart.
class JavaScriptBridge {
  /// Name of the primary platform channel used for RPC messages.
  static const String channelName = 'WebviewUltraRpcBridge';

  final Map<String, JavaScriptHandlerCallback> _handlers =
      <String, JavaScriptHandlerCallback>{};

  /// Registers a typed JavaScript handler.
  void addHandler(String name, JavaScriptHandlerCallback callback) {
    _handlers[name] = callback;
  }

  /// Removes a registered JavaScript handler.
  void removeHandler(String name) {
    _handlers.remove(name);
  }

  /// Clears all handlers.
  void clearHandlers() {
    _handlers.clear();
  }

  /// JavaScript snippet injected into the page to setup the `window.flutter_inappwebview`
  /// and `window.webview_ultra` RPC client and Promise dispatcher.
  static const String bridgeInjectionScript = r'''
(function() {
  if (window.__webview_ultra_bridge_installed) return;
  window.__webview_ultra_bridge_installed = true;

  var callbacks = {};
  var callbackId = 0;

  var bridge = {
    callHandler: function(handlerName) {
      var args = Array.prototype.slice.call(arguments, 1);
      var currentId = ++callbackId;

      return new Promise(function(resolve, reject) {
        callbacks[currentId] = { resolve: resolve, reject: reject };

        var payload = JSON.stringify({
          id: currentId,
          handlerName: handlerName,
          args: args
        });

        if (window.WebviewUltraRpcBridge && window.WebviewUltraRpcBridge.postMessage) {
          window.WebviewUltraRpcBridge.postMessage(payload);
        } else if (window.flutter_inappwebview && window.flutter_inappwebview.postMessage) {
          window.flutter_inappwebview.postMessage(payload);
        } else {
          delete callbacks[currentId];
          reject(new Error('WebviewUltra RPC bridge channel is not available'));
        }
      });
    },

    _resolveHandler: function(id, result, error) {
      var callback = callbacks[id];
      if (callback) {
        delete callbacks[id];
        if (error) {
          callback.reject(new Error(error));
        } else {
          callback.resolve(result);
        }
      }
    }
  };

  window.webview_ultra = bridge;
  window.flutter_inappwebview = bridge;
})();
''';

  /// Handles incoming raw message from JavaScript channel, routes it to the Dart handler,
  /// and evaluates JS to resolve the Promise.
  Future<String?> handleIncomingMessage(
    String rawJson,
    Future<void> Function(String javascriptCode) evaluateJs,
  ) async {
    try {
      final data = jsonDecode(rawJson);
      if (data is! Map<String, dynamic>) return null;

      final id = data['id'];
      final handlerName = data['handlerName'] as String?;
      final rawArgs = data['args'];
      final args = rawArgs is List ? rawArgs : <dynamic>[];

      if (handlerName == null || !_handlers.containsKey(handlerName)) {
        final errorMsg = jsonEncode("Handler '$handlerName' is not registered in Dart");
        await evaluateJs('window.webview_ultra._resolveHandler($id, null, $errorMsg);');
        return null;
      }

      final handler = _handlers[handlerName]!;
      dynamic result;
      try {
        result = await handler(args);
        final resultJson = jsonEncode(result);
        await evaluateJs('window.webview_ultra._resolveHandler($id, $resultJson, null);');
      } catch (e) {
        final errorMsg = jsonEncode(e.toString());
        await evaluateJs('window.webview_ultra._resolveHandler($id, null, $errorMsg);');
      }
    } catch (e) {
      // Ignored malformed messages
    }
    return null;
  }
}
