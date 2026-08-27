#ifndef FLUTTER_PLUGIN_WEBVIEW_ULTRA_PLUGIN_H_
#define FLUTTER_PLUGIN_WEBVIEW_ULTRA_PLUGIN_H_

#include <flutter/method_channel.h>
#include <flutter/plugin_registrar_windows.h>

#include <memory>

namespace webview_ultra {

class WebviewUltraPlugin : public flutter::Plugin {
 public:
  static void RegisterWithRegistrar(flutter::PluginRegistrarWindows *registrar);

  WebviewUltraPlugin();

  virtual ~WebviewUltraPlugin();

  // Disallow copy and assign.
  WebviewUltraPlugin(const WebviewUltraPlugin&) = delete;
  WebviewUltraPlugin& operator=(const WebviewUltraPlugin&) = delete;

  // Called when a method is called on this plugin's channel from Dart.
  void HandleMethodCall(
      const flutter::MethodCall<flutter::EncodableValue> &method_call,
      std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result);
};

}  // namespace webview_ultra

#endif  // FLUTTER_PLUGIN_WEBVIEW_ULTRA_PLUGIN_H_
