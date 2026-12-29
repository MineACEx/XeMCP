import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as lg;

import 'glass.dart';

Future<T?> showAppSheet<T>({
  required BuildContext context,
  required double height,
  required WidgetBuilder builder,
}) {
  final safe = MediaQuery.viewPaddingOf(context).bottom;
  final gap = (safe + 14).clamp(28.0, double.infinity);
  return lg.GlassModalSheet.show<T>(
    context: context,
    settings: sheetSettings(context),
    quality: lg.GlassQuality.standard,
    enableSaturationGlow: false,
    enableInteractionGlow: false,
    stretch: 0,
    interactionScale: 1,
    sheetAnimationStyle: const AnimationStyle(
      duration: Duration(milliseconds: 290),
      reverseDuration: Duration(milliseconds: 235),
      curve: Curves.easeOutCubic,
    ),
    halfSize: ((height + gap) / MediaQuery.sizeOf(context).height).clamp(
      .40,
      .86,
    ),
    bottomMargin: gap,
    horizontalMargin: 14,
    topBorderRadius: 30,
    bottomBorderRadius: 30,
    builder: builder,
  );
}
