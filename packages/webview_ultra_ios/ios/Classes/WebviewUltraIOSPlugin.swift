import Flutter
import UIKit

public class WebviewUltraIOSPlugin: NSObject, FlutterPlugin {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let factory = UltraWebViewFactory(messenger: registrar.messenger())
    registrar.register(factory, withId: "dev.webview_ultra.webview")
  }
}
