import 'g2_shape.dart';

import 'package:cupertino_ui/cupertino_ui.dart';

// Keep a small luminance step above OLED black under the glass.
const _grouped = CupertinoDynamicColor.withBrightness(
  color: Color(0xFFF2F2F7),
  darkColor: Color(0xFF0B0B0D),
);
const _surface = CupertinoDynamicColor.withBrightness(
  color: Color(0xFFFFFFFF),
  darkColor: Color(0xFF1C1C1E),
);
const _iconWell = CupertinoDynamicColor.withBrightness(
  color: Color(0xFFF2F2F7),
  darkColor: Color(0xFF2C2C2E),
);

class SurfaceFade extends StatelessWidget {
  const SurfaceFade({super.key, required this.dark, required this.child});
  final bool dark;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    Widget fade(int ms, double delay, Widget Function(double) build) =>
        TweenAnimationBuilder<double>(
          tween: Tween(end: dark ? 1 : 0),
          duration: Duration(milliseconds: reduced ? 0 : ms),
          curve: Interval(delay, 1, curve: const Cubic(.33, 0, .18, 1)),
          builder: (_, t, _) => build(t),
        );
    return fade(
      490,
      0,
      (page) => fade(
        420,
        .06,
        (card) => fade(340, .12, (action) => _Tone(page, card, action, child)),
      ),
    );
  }
}

class _Tone extends InheritedWidget {
  const _Tone(this.page, this.card, this.action, Widget content)
    : super(child: content);
  final double page, card, action;
  @override
  bool updateShouldNotify(_Tone old) =>
      page != old.page || card != old.card || action != old.action;
}

Color actionTone(BuildContext context, Color light, Color dark) {
  final tone = context.dependOnInheritedWidgetOfExactType<_Tone>();
  if (tone == null) {
    return CupertinoTheme.brightnessOf(context) == Brightness.dark
        ? dark
        : light;
  }
  return Color.lerp(light, dark, tone.action)!;
}

Color _mix(BuildContext context, CupertinoDynamicColor pair) {
  final tone = context.dependOnInheritedWidgetOfExactType<_Tone>();
  if (tone == null) return pair.resolveFrom(context);
  final t = identical(pair, _grouped)
      ? tone.page
      : identical(pair, _surface)
      ? tone.card
      : tone.action;
  return Color.lerp(pair.color, pair.darkColor, t)!;
}

Color iconWell(BuildContext context) => _mix(context, _iconWell);
Color pageBackground(BuildContext context) => CardCorners.isModern(context)
    ? _mix(context, _grouped)
    : CupertinoTheme.brightnessOf(context) == Brightness.dark
    ? CupertinoColors.systemGroupedBackground.resolveFrom(context)
    : const Color(0xFFF2F2F7);
Color headingInk(BuildContext context) => CardCorners.isModern(context)
    ? CupertinoColors.label.resolveFrom(context)
    : CupertinoTheme.brightnessOf(context) == Brightness.dark
    ? CupertinoColors.label.resolveFrom(context)
    : const Color(0xFF18191D);

Color panelBackground(BuildContext context) => CardCorners.isModern(context)
    ? _mix(context, _surface)
    : CupertinoTheme.brightnessOf(context) == Brightness.dark
    ? CupertinoColors.secondarySystemGroupedBackground.resolveFrom(context)
    : const Color(0xFFFFFFFF);

Color blueButtonInk(BuildContext context) =>
    actionTone(context, const Color(0xFFC2E5FF), const Color(0xFFACD9FF));
