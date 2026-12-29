import 'package:xe_mcp/core/native_bridge.dart';
import 'package:xe_mcp/ui/widgets/inset_section.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:xe_mcp/core/app_theme.dart';
import 'package:xe_mcp/core/app_locale.dart';
import 'package:xe_mcp/ui/theme_page.dart';
import 'package:xe_mcp/ui/widgets/type_weight.dart';
import 'package:xe_mcp/ui/widgets/g2_shape.dart';
import 'package:xe_mcp/ui/widgets/g2_button.dart';

void main() {
  testWidgets('Theme at maximum weight in all locales', (t) async {
    t.view.physicalSize = const Size(360, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      NativeBridge.channel,
      (call) async => null,
    );
    final l = AppLocale.instance;
    AppTheme.instance.previewWeight(400);
    for (final lang in kAppLanguages) {
      await l.setLanguage(lang.code);
      await t.pumpWidget(
        CupertinoApp(
          key: ValueKey(lang.code),
          home: LocaleScope(
            locale: l,
            child: Directionality(
              textDirection: l.isRtl ? TextDirection.rtl : TextDirection.ltr,
              child: const TypeWeight(
                base: 700,
                child: CardCorners(liquid: true, child: ThemePage()),
              ),
            ),
          ),
        ),
      );
      expect(
        find.byKey(const ValueKey('weight-slider')),
        findsOneWidget,
        reason: lang.code,
      );
      expect(t.takeException(), isNull, reason: lang.code);
    }
  });
  testWidgets('Holding a button blocks scrolling until release', (t) async {
    for (final modern in [false, true]) {
      final c = ScrollController();
      var taps = 0;
      await t.pumpWidget(
        CupertinoApp(
          home: CardCorners(
            liquid: modern,
            child: ListView(
              controller: c,
              children: [
                const SizedBox(height: 200),
                G2FilledButton(label: 'Go', onPressed: () => taps++),
                const SizedBox(height: 1600),
              ],
            ),
          ),
        ),
      );
      final f = find.byType(G2FilledButton);
      final g = await t.startGesture(t.getCenter(f));
      await t.pump(const Duration(milliseconds: 600));
      await g.moveBy(const Offset(0, -50));
      await g.moveBy(const Offset(0, -80));
      await g.up();
      await t.pump();
      expect(c.offset, 0);
      expect(taps, 0);
      await t.tap(f);
      expect(taps, 1);
      await t.dragFrom(const Offset(100, 450), const Offset(0, -150));
      await t.pumpAndSettle();
      expect(c.offset, greaterThan(0));
      await t.pumpWidget(const SizedBox());
      c.dispose();
    }
  });

  testWidgets(
    'Short labels keep values at the trailing inset and preserve intermediate weights',
    (t) async {
      AppTheme.instance.previewWeight(153);
      expect(AppTheme.instance.fontWeight, 453);
      await t.pumpWidget(
        CupertinoApp(
          home: TypeWeight(
            base: AppTheme.instance.fontWeight,
            child: const Column(
              children: [
                InfoRow(label: 'OS', value: 'Android'),
                InfoRow(label: 'Rust core', value: '1.0.0'),
              ],
            ),
          ),
        ),
      );
      for (final value in ['Android', '1.0.0']) {
        final f = find.text(value);
        expect(
          t.getRect(f).right,
          t.getRect(find.byType(InfoRow).first).right - 16,
        );
        expect(t.widget<Text>(f).style!.fontWeight!.value, 453);
      }
    },
  );
  testWidgets('Check update spinner animates while input disabled', (t) async {
    for (final modern in [true, false]) {
      await t.pumpWidget(
        CupertinoApp(
          home: Center(
            child: CardCorners(
              liquid: modern,
              child: const G2FilledButton(
                label: 'Check',
                onPressed: null,
                loading: true,
              ),
            ),
          ),
        ),
      );
      final f = find.byType(CupertinoActivityIndicator);
      expect(f, findsOneWidget);
      expect(t.widget<CupertinoActivityIndicator>(f).animating, isTrue);
      await t.pump(const Duration(milliseconds: 100));
      expect(t.binding.hasScheduledFrame, isTrue);
    }
  });
}
