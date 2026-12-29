import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as lg;

import 'palette.dart';

import 'dart:ui' show ImageFilter;

import 'package:cupertino_ui/cupertino_ui.dart';

import '../../core/app_theme.dart';
import 'g2_shape.dart';

class Glass extends StatelessWidget {
  const Glass({
    super.key,
    required this.child,
    this.radius = 0,
    this.capsule = false,
    this.gaussianOnly = false,
    this.strength = 1,
  });
  final bool capsule, gaussianOnly;
  final Widget child;
  final double radius, strength;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: AppTheme.instance.glassRevision,
    child: child,
    builder: (context, content) {
      final theme = AppTheme.instance;
      if (!gaussianOnly && theme.liquid && strength > 0) {
        return lg.GlassContainer(
          quality: glassOverride,
          shape: capsule
              ? const lg.LiquidRoundedSuperellipse(borderRadius: 100)
              : lg.LiquidRoundedRectangle(borderRadius: radius),
          useOwnLayer: true,
          settings: glassSettings(context).copyWith(visibility: strength),
          child: content,
        );
      }
      final sigma = theme.classicBlur * strength;
      final bg = panelBackground(context);
      final layer = BackdropFilter(
        enabled: sigma > 0,
        filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
        child: ColoredBox(
          color: bg.withValues(alpha: theme.classicAlpha * strength),
          child: content!,
        ),
      );
      return !capsule && radius == 0
          ? ClipRect(child: layer)
          : ClipPath(
              clipper: ShapeBorderClipper(
                shape: capsule
                    ? const SmoothCapsule()
                    : G2RoundedRectangleBorder(radius: radius),
              ),
              child: layer,
            );
    },
  );
}

lg.LiquidGlassSettings glassSettings(BuildContext context) {
  final theme = AppTheme.instance;
  final dark = CupertinoTheme.brightnessOf(context) == Brightness.dark;
  final base = dark
      ? lg.LiquidGlassSettings.ios27Dark
      : lg.LiquidGlassSettings.ios27Light;
  return base.copyWith(
    rimShade: dark ? 1.18 : 1.36,
    edgeAbsorption: dark ? .045 : .065,
    glassColor: (dark ? const Color(0xFF1C1C1E) : base.glassColor).withValues(
      alpha: theme.alpha,
    ),
    blur: theme.blur * .06,
    frost: theme.blur * .58,
    refractiveIndex: 1 + .35 * theme.refraction,
  );
}

lg.LiquidGlassSettings get lensSettings =>
    lg.LiquidGlassSettings.ios27Indicator.copyWith(
      rimShade: 1.32,
      refractiveIndex: 1 + .25 * AppTheme.instance.refraction,
    );

/// Keep the readable frost inside the platter even with a clear tab bar.
lg.LiquidGlassSettings modalSettings(BuildContext context) {
  final settings = glassSettings(context);
  final sigma = AppTheme.instance.blur;
  return settings.copyWith(
    blur: 1.2,
    frost: (12 + sigma * .4).clamp(12.0, 24.0),
    frostOpacity: .95,
    glassColor: settings.glassColor.withValues(
      alpha: settings.glassColor.a.clamp(.28, .82),
    ),
  );
}

/// Use one blur pass on the moving panel.
lg.LiquidGlassSettings sheetSettings(BuildContext context) {
  final settings = modalSettings(context);
  return settings.copyWith(blur: settings.frost.clamp(12.0, 18.0), frost: 0);
}

lg.LiquidGlassSettings capsuleSettings(BuildContext context) =>
    glassSettings(context).copyWith(
      thickness: 14,
      frost: AppTheme.instance.blur * .08,
      frostOpacity: .35,
    );

// Preserve each widget's original renderer at the default setting.
lg.GlassQuality? get glassOverride => switch (AppTheme.instance.glassLevel) {
  0 => lg.GlassQuality.standard,
  2 => lg.GlassQuality.premium,
  _ => null,
};
lg.GlassQuality get actionQuality => glassOverride ?? lg.GlassQuality.premium;
bool get enhancedGlass =>
    AppTheme.instance.liquid && AppTheme.instance.glassLevel == 2;
