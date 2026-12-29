import 'package:flutter_test/flutter_test.dart';
import 'package:xe_mcp/core/local_history.dart';
import 'package:xe_mcp/core/native_bridge.dart';
import 'package:xe_mcp/ui/local_home.dart';

void main() {
  test('Capacity uses used / total GiB; inconsistent values stay unknown', () {
    const gib = 1073741824;
    expect(
      capacity({'availableBytes': gib, 'totalBytes': gib * 4}),
      '3.0 / 4.0 GiB',
    );
    expect(capacity({'availableBytes': 5, 'totalBytes': 4}), '—');
    expect(capacity(null), '—');
  });
  test('Corrupt records do not crash the history page', () {
    expect(LocalHistory.decode('!'), isEmpty);
    expect(
      LocalHistory.decode('[null,{},{"at":"?","decision":"invalid"}]'),
      isEmpty,
    );
  });
  testWidgets(
    'History is capped, searchable, newest first, and can be cleared',
    (t) async {
      final values = <String, String>{};
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        NativeBridge.channel,
        (call) async {
          if (call.method == 'get') return values[call.arguments];
          if (call.method == 'put') {
            final args = call.arguments as Map;
            values[args['key'] as String] = args['value'] as String;
          }
          return null;
        },
      );
      await NativeBridge.setThemeMode('dark');
      for (int i = 0; i < LocalHistory.limit; i++) {
        await LocalHistory.append(Decision.denied);
      }
      await LocalHistory.append(Decision.allowed);
      final rows = await LocalHistory.read();
      expect(rows.length, LocalHistory.limit);
      expect(rows.first.decision, Decision.allowed);
      expect(rows.last.decision, Decision.denied);
      expect(rows.first.matches(' allow ', 'Allowed'), isTrue);
      expect(rows.first.matches('denied', 'Allowed'), isFalse);
      await LocalHistory.clear();
      expect(await LocalHistory.read(), isEmpty);
      expect(await NativeBridge.getThemeMode(), 'dark');
    },
  );
}
