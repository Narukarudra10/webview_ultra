import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:webview_ultra/webview_ultra.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('WebviewUltraController initialization test', (WidgetTester tester) async {
    final controller = WebviewUltraController();
    expect(controller.progress, 0.0);
    expect(controller.url, isNull);
    controller.dispose();
  });
}
