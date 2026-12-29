import 'package:flutter_test/flutter_test.dart';
import 'package:xe_mcp/main.dart' as demo;
import 'package:xe_mcp/ui/theme_page.dart';
import 'package:xe_mcp/ui/widgets/g2_button.dart';

void main() {
  testWidgets('Skip opens the offline theme demo', (tester) async {
    await demo.main();
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    await tester.tap(find.byType(RoundGlassAction).first);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(ThemePage), findsOneWidget);
  });
}
