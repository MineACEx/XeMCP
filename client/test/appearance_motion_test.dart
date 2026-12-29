import 'package:xe_mcp/ui/widgets/app_sheet.dart';
import 'package:xe_mcp/ui/widgets/scroll_collapse_page.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as lg;
import 'package:flutter/services.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xe_mcp/core/app_theme.dart';
import 'package:xe_mcp/ui/theme_page.dart';
import 'package:xe_mcp/ui/widgets/g2_shape.dart';

void main() {
  const channel = MethodChannel('xemcp/local');
  setUp(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (_) async => null),
  );
  tearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null),
  );
  testWidgets(
    'glass presets preserve the original middle tier and enable sheet effects at high',
    (tester) async {
      final theme = AppTheme.instance;
      final key = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        CupertinoApp(navigatorKey: key, home: const ThemePage()),
      );
      await tester.pumpAndSettle();
      final levels = find.byKey(const ValueKey('glass-level'));
      expect(tester.widget<lg.GlassSegmentedControl>(levels).selectedIndex, 1);
      for (final i in [0, 2, 1]) {
        await tester.ensureVisible(levels);
        await tester.pumpAndSettle();
        final r = tester.getRect(levels);
        await tester.tapAt(r.centerLeft + Offset(r.width * (i + .5) / 3, 0));
        await tester.pumpAndSettle();
        expect(theme.glassLevel, i);
        final bar = tester.widget<lg.GlassTabBar>(
          find.byType(lg.GlassTabBar).first,
        );
        expect(
          bar.quality,
          i == 0 ? lg.GlassQuality.standard : lg.GlassQuality.premium,
        );
        showAppSheet<void>(
          context: tester.element(levels),
          height: 340,
          builder: (_) => const Text('test'),
        );
        await tester.pumpAndSettle();
        final sheet = tester.widget<lg.GlassModalSheetScaffold>(
          find.byType(lg.GlassModalSheetScaffold),
        );
        expect(sheet.enableInteractionGlow, i == 2);
        expect(sheet.enableSaturationGlow, i == 2);
        expect(sheet.stretch, i == 2 ? 0.5 : 0);
        expect(sheet.interactionScale, i == 2 ? 1.01 : 1);
        key.currentState!.pop();
        await tester.pumpAndSettle();
      }
    },
  );
  testWidgets('appearance mark changes course while in flight', (tester) async {
    final theme = AppTheme.instance;
    await theme.setMode('system');
    await tester.pumpWidget(
      const CupertinoApp(home: CardCorners(liquid: true, child: ThemePage())),
    );
    await tester.pumpAndSettle();
    final dot = find.byKey(const ValueKey('approval-dot'));
    expect(dot, findsWidgets);
    await theme.setApprovalBadge(false);
    await tester.pumpAndSettle();
    expect(dot, findsNothing);
    await theme.setApprovalBadge(true);
    await tester.pumpAndSettle();
    expect(dot, findsWidgets);
    double y() =>
        tester.getCenter(find.byKey(const ValueKey('appearance-check'))).dy;
    final first = y();
    await theme.setMode('dark');
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 110));
    final moving = y();
    expect(moving, greaterThan(first));
    await theme.setMode('light');
    await tester.pump();
    await tester.pump();
    expect(y(), closeTo(moving, .1));
    await tester.pumpAndSettle();
    final light = y();
    await theme.setMode('dark');
    await tester.pumpAndSettle();
    expect(light, inExclusiveRange(first, y()));
    await theme.setMode('system');
    await tester.pumpAndSettle();
  });
  testWidgets('preview search owns a long drag and releases the page', (
    tester,
  ) async {
    await AppTheme.instance.changeMaterial(true);
    await tester.pumpWidget(
      const CupertinoApp(home: CardCorners(liquid: true, child: ThemePage())),
    );
    await tester.pumpAndSettle();
    final bar = find.byWidgetPredicate(
      (w) => w is lg.GlassTabBar && w.extraButton != null,
    );
    await Scrollable.ensureVisible(tester.element(bar), alignment: .5);
    await tester.pumpAndSettle();
    final position = Scrollable.of(tester.element(bar)).position;

    final origin = position.pixels;

    final delta = Offset(0, origin > 100 ? 80 : -80);
    final finger = await tester.startGesture(
      tester.getRect(bar).centerRight - const Offset(32, 0),
    );
    await tester.pump(const Duration(milliseconds: 650));
    await finger.moveBy(delta);
    await tester.pump();
    expect(position.pixels, closeTo(origin, .1));
    await finger.up();
    await tester.pumpAndSettle();
    await tester.dragFrom(
      tester.getRect(bar).center - const Offset(0, 56),
      delta,
    );
    await tester.pump();
    expect((position.pixels - origin).abs(), greaterThan(2));
    await tester.pumpAndSettle();
  });
  testWidgets('long home lists only build nearby rows with either header', (
    tester,
  ) async {
    for (final modern in [true, false]) {
      final built = <int>{};
      await tester.pumpWidget(
        CupertinoApp(
          home: CardCorners(
            liquid: modern,
            child: ScrollCollapsePage(
              key: ValueKey(modern),
              title: 'Home',
              lazy: true,
              children: [
                for (int i = 0; i < 100; i++)
                  Builder(
                    builder: (_) {
                      built.add(i);
                      return SizedBox(height: 100, child: Text('row $i'));
                    },
                  ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(built, contains(0));
      expect(built.length, lessThan(25));
      await tester.drag(
        find.byType(CustomScrollView).first,
        const Offset(0, -500),
      );
      await tester.pumpAndSettle();
      expect(built, contains(10));
      expect(built, isNot(contains(99)));
    }
  });
  test('both blur settings retain 100 independently', () async {
    final t = AppTheme.instance;
    t.previewGlass(130, .4);
    expect(t.blur, 100);
    await t.changeMaterial(false);
    t.previewGlass(100, .7);
    await t.changeMaterial(true);
    expect(t.blur, 100);
    expect(t.classicBlur, 100);
  });
  test('capsule retains stadium bounds and round tips', () {
    const rect = Rect.fromLTWH(0, 0, 240, 60);
    final path = const SmoothCapsule().getOuterPath(rect);
    expect(path.getBounds().width, closeTo(240, .01));
    expect(path.getBounds().height, closeTo(60, .01));
    expect(path.contains(const Offset(.1, 30)), isTrue);
    expect(path.contains(const Offset(2, 2)), isFalse);
  });
}
