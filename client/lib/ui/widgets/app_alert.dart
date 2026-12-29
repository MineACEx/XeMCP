import 'palette.dart';

import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as lg;
import 'package:cupertino_ui/cupertino_ui.dart';

import 'g2_shape.dart';
import 'glass.dart';

/// Match the Cupertino entry spring and exit fade. Dissolve the material
/// inside the shader to keep the backdrop visible during the transition.
Future<T?> showAppDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = false,
}) {
  if (!CardCorners.isModern(context)) {
    return showCupertinoDialog<T>(
      context: context,
      builder: builder,
      barrierDismissible: barrierDismissible,
    );
  }
  final reduced = MediaQuery.disableAnimationsOf(context);
  final route = _AlertRoute<T>(
    context: context,
    builder: builder,
    barrierDismissible: barrierDismissible,
    transitionDuration: reduced
        ? Duration.zero
        : const Duration(milliseconds: 250),
    transitionBuilder: (context, animation, secondary, child) =>
        AnimatedBuilder(
          animation: animation,
          child: child,
          builder: (ctx, dialog) {
            final exiting = animation.status == AnimationStatus.reverse;
            // Detach the filter while the barrier is still mounted. This
            // leaves an unfiltered frame before the overlay is removed.
            if (animation.isDismissed || (exiting && animation.value <= .012)) {
              return const SizedBox.shrink();
            }
            return ScaleTransition(
              scale: reduced || exiting
                  ? const AlwaysStoppedAnimation(1.0)
                  : animation.drive(Tween(begin: 1.30, end: 1.0)),
              // Use the library's plain dissolve during exit so the glass
              // and its labels reach zero opacity on the same frame.
              child: lg.GlassAccessibilityScope(
                reduceMotion: true,
                child: lg.GlassMaterializeTransition(
                  animation: exiting
                      ? animation.drive(
                          CurveTween(curve: const Interval(.012, 1)),
                        )
                      : animation,
                  scaleFrom: 1,
                  contentSigma: 0,
                  child: dialog!,
                ),
              ),
            );
          },
        ),
  );
  return Navigator.of(context, rootNavigator: true).push<T>(route).then((
    result,
  ) async {
    // Avoid changing the page under the glass during the reverse animation.
    await route.completed;
    return result;
  });
}

// Preserve the Cupertino entrance. A bounded exit prevents the long
// spring tail from leaving a nearly invisible filter over the page.
class _AlertRoute<T> extends CupertinoDialogRoute<T> {
  _AlertRoute({
    required super.context,
    required super.builder,
    required super.barrierDismissible,
    required super.transitionBuilder,
    required super.transitionDuration,
  });
  @override
  Curve get barrierCurve => Curves.linear;
  @override
  Duration get reverseTransitionDuration => transitionDuration == Duration.zero
      ? Duration.zero
      : const Duration(milliseconds: 190);
  @override
  Simulation createSimulation({required bool forward}) => forward
      ? super.createSimulation(forward: true)
      : _Dismiss(
          controller!.value,
          reverseTransitionDuration.inMilliseconds / 1000,
        );
}

class _Dismiss extends Simulation {
  _Dismiss(this.start, this.seconds);
  final double start, seconds;
  @override
  double x(double time) {
    if (isDone(time)) return 0;
    final t = 1 - time / seconds;
    return start * t * t;
  }

  @override
  double dx(double time) =>
      isDone(time) ? 0 : -2 * start * (1 - time / seconds) / seconds;
  @override
  bool isDone(double time) => time >= seconds;
}

class AppAlert extends StatelessWidget {
  const AppAlert({
    super.key,
    required this.title,
    required this.content,
    required this.actions,
  });
  final Text title, content;
  final List<CupertinoDialogAction> actions;

  @override
  Widget build(BuildContext context) {
    if (!CardCorners.isModern(context) ||
        title.data == null ||
        actions.any(
          (a) => a.child is! Text || (a.child as Text).data == null,
        )) {
      return CupertinoAlertDialog(
        title: title,
        content: content,
        actions: actions,
      );
    }
    final route = ModalRoute.of(context)?.animation;
    if (route == null) return _dialog(context, null);
    return AnimatedBuilder(
      animation: route,
      builder: (context, _) => _dialog(context, route),
    );
  }

  Widget _dialog(BuildContext context, Animation<double>? route) {
    final surface = modalSettings(context);
    final fade = route?.status == AnimationStatus.reverse
        ? const Interval(
            .06,
            1,
            curve: Curves.easeInOut,
          ).transform(route!.value.clamp(0.0, 1.0))
        : 1.0;
    return lg.GlassDialog(
      title: title.data,
      quality: lg.GlassQuality.premium,
      actionShape: const lg.LiquidRoundedSuperellipse(borderRadius: 24),
      message: content.style == null ? content.data : null,
      content: content.style != null || content.data == null ? content : null,
      settings: surface.copyWith(
        blur: surface.blur * fade,
        frost: surface.frost * fade,
        frostOpacity: surface.frostOpacity * fade,
        refractiveIndex: 1 + (surface.refractiveIndex - 1) * fade,
      ),
      actions: [
        for (final a in actions)
          lg.GlassDialogAction(
            label: (a.child as Text).data!,
            isPrimary: a.isDefaultAction,
            foregroundColor:
                a.isDefaultAction &&
                    !a.isDestructiveAction &&
                    a.onPressed != null
                ? blueButtonInk(context)
                : null,
            isDestructive: a.isDestructiveAction,
            onPressed: a.onPressed,
          ),
      ],
    );
  }
}
