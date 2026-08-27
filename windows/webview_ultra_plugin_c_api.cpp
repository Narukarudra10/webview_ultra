#include "include/webview_ultra/webview_ultra_plugin_c_api.h"

#include <flutter/plugin_registrar_windows.h>

#include "webview_ultra_plugin.h"

void WebviewUltraPluginCApiRegisterWithRegistrar(
    FlutterDesktopPluginRegistrarRef registrar) {
  webview_ultra::WebviewUltraPlugin::RegisterWithRegistrar(
      flutter::PluginRegistrarManager::GetInstance()
          ->GetRegistrar<flutter::PluginRegistrarWindows>(registrar));
}
