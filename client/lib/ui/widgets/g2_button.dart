import 'glass.dart';
import 'button_hold.dart';
import 'type_weight.dart';
import 'palette.dart';
import 'app_icon.dart';

import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as lg;
import 'package:cupertino_ui/cupertino_ui.dart';

import 'g2_shape.dart';

/// Full-width filled primary button with G2-continuous corners.
class G2FilledButton extends StatelessWidget {
  const G2FilledButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.radius = 14,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final double radius;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final active = onPressed != null;
    final color = active
        ? CupertinoColors.activeBlue.resolveFrom(context)
        : CupertinoColors.systemGrey3.resolveFrom(context);
    if (CardCorners.isModern(context)) {
      return GlassPrimaryAction(
        label: label,
        onPressed: onPressed,
        loading: loading,
      );
    }
    return ButtonHold(
      enabled: active && !loading,
      child: CupertinoButton(
        padding: EdgeInsets.zero,
        minimumSize: Size.zero,
        pressedOpacity: 0.45,
        onPressed: loading ? null : onPressed,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 15),
          alignment: Alignment.center,
          decoration: ShapeDecoration(
            color: color,
            shape: G2RoundedRectangleBorder(radius: radius),
          ),
          child: loading
              ? const CupertinoActivityIndicator(
                  radius: 9,
                  color: CupertinoColors.white,
                )
              : FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: (const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: CupertinoColors.white,
                    )).withAppWeight(context),
                  ),
                ),
        ),
      ),
    );
  }
}

/// Prominent glass supplies the active foreground. Disabled buttons receive
/// no accent tint, so the library can render its neutral disabled material.
class GlassPrimaryAction extends StatelessWidget {
  const GlassPrimaryAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.height = 52,
    this.destructive = false,
  });
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final double height;
  final bool destructive;
  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    final ink = destructive && (enabled || loading)
        ? const Color(0xFF63030C)
        : enabled || loading
        ? blueButtonInk(context)
        : actionTone(context, const Color(0xFF666670), const Color(0xFFB5B5BE));
    final button = ButtonHold(
      enabled: enabled,
      child: lg.GlassButton.custom(
        useOwnLayer: true,
        quality: actionQuality,
        settings: capsuleSettings(context),
        width: double.infinity,
        height: height,
        shape: lg.LiquidRoundedSuperellipse(borderRadius: height / 2),
        style: lg.GlassButtonStyle.prominent,
        tintColor: enabled || loading
            ? (destructive
                      ? actionTone(
                          context,
                          const Color(0xFFFF7977),
                          const Color(0xFFFF6967),
                        )
                      : CupertinoColors.activeBlue.resolveFrom(context))
                  .withValues(alpha: .73)
            : null,
        enabled: enabled,
        onTap: () {
          if (enabled) onPressed!();
        },
        child: loading
            ? const SizedBox.shrink()
            : FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: height < 48 ? 16 : 17,
                    fontWeight: FontWeight.w600,
                    color: ink,
                  ).withAppWeight(context),
                ),
              ),
      ),
    );
    if (!loading) return button;
    return Stack(
      alignment: Alignment.center,
      children: [
        button,
        Semantics(
          label: label,
          child: const CupertinoActivityIndicator(
            radius: 10,
            color: CupertinoColors.white,
          ),
        ),
      ],
    );
  }
}

enum RoundGlyph { edit, skip, back }

class RoundGlassAction extends StatelessWidget {
  const RoundGlassAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.glyphColor,
    this.tint,
  });
  final RoundGlyph icon;
  final String label;
  final VoidCallback? onPressed;
  final Color? glyphColor;
  final Color? tint;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      excludeFromSemantics: true,
      behavior: HitTestBehavior.opaque,
      onTap: onPressed,
      // Enter both drag arenas before the enclosing Scrollable/PageView.
      // The glass layer already follows raw movement; consume the drag here.
      onVerticalDragStart: onPressed == null ? null : (_) {},
      onHorizontalDragStart: onPressed == null ? null : (_) {},
      onLongPressStart: onPressed == null
          ? null
          : (_) {
              final scroll = PrimaryScrollController.maybeOf(context);
              if (scroll != null &&
                  scroll.positions.length == 1 &&
                  scroll.position.isScrollingNotifier.value) {
                scroll.jumpTo(scroll.offset);
              }
            },
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: lg.GlassButton.custom(
          quality: glassOverride,
          width: 40,
          height: 40,
          shape: const lg.LiquidOval(),
          label: label,
          tintColor: tint,
          enabled: onPressed != null,
          onTap: () {
            onPressed?.call();
          },
          child: AppIcon(
            switch (icon) {
              RoundGlyph.back => CupertinoIcons.chevron_left,
              RoundGlyph.skip => CupertinoIcons.chevron_right_2,
              RoundGlyph.edit => CupertinoIcons.pencil,
            },
            size: icon == RoundGlyph.edit ? 21 : 26,
            color: glyphColor,
          ),
        ),
      ),
    );
  }
}

class GlassDestructiveAction extends GlassPrimaryAction {
  const GlassDestructiveAction({
    super.key,
    required super.label,
    required super.onPressed,
    super.loading,
  }) : super(destructive: true);
}
