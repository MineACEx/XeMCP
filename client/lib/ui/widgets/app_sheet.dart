import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as lg;

import 'glass.dart';

Future<T?> showAppSheet<T>({
  required BuildContext context,
  required double height,
  required WidgetBuilder builder,
}) {
  final enhance = enhancedGlass;
  final motion = enhance && !MediaQuery.disableAnimationsOf(context);
  final safe = MediaQuery.viewPaddingOf(context).bottom;
  final gap = (safe + 14).clamp(28.0, double.infinity);
  return lg.GlassModalSheet.show<T>(
    context: context,
    settings: sheetSettings(context),
    quality: enhance ? lg.GlassQuality.premium : lg.GlassQuality.standard,
    enableSaturationGlow: enhance,
    enableInteractionGlow: enhance,
    stretch: motion ? 0.5 : 0,
    interactionScale: motion ? 1.01 : 1,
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
