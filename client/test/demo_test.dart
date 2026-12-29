import 'package:xe_mcp/ui/update_page.dart';
import 'package:xe_mcp/core/native_bridge.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xe_mcp/main.dart' as demo;
import 'package:xe_mcp/ui/local_home.dart';
import 'package:xe_mcp/ui/widgets/g2_button.dart';

void main() {
  testWidgets('Skip opens the offline device home', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      NativeBridge.channel,
      (call) async {
        if (call.method == 'snapshot')
          return {
            'marketName': 'Test device',
            'batteryPercent': 82,
            'batteryCelsius': 31.5,
          };
        return null;
      },
    );
    await demo.main();
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    await tester.tap(find.byType(RoundGlassAction).first);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.byType(LocalHome), findsOneWidget);
    expect(find.text('Test device'), findsOneWidget);
    expect(find.textContaining('82%'), findsOneWidget);
    final title = updateText(tester.element(find.byType(LocalHome)), 4);
    await tester.tap(find.text(title));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(UpdatePage), findsOneWidget);
  });
}
