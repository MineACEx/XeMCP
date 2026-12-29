import 'g2_shape.dart';

import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as lg;

import '../../core/app_theme.dart';
import 'glass.dart';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/physics.dart';

class CapsuleControl extends StatelessWidget {
  const CapsuleControl({
    super.key,
    required this.value,
    required this.max,
    required this.divisions,
    required this.onChanged,
    required this.onChangeEnd,
    this.toggle = false,
  });
  final double value, max;
  final int? divisions;
  final bool toggle;
  final ValueChanged<double> onChanged, onChangeEnd;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: AppTheme.instance.glassRevision,
    builder: (context, _) {
      if (!AppTheme.instance.liquid) {
        return _ClassicControl(
          value: value,
          max: max,
          divisions: divisions,
          onChanged: onChanged,
          onChangeEnd: onChangeEnd,
          toggle: toggle,
        );
      }
      return SizedBox(
        height: 46,
        width: toggle ? 66 : double.infinity,
        child: Center(
          child: toggle
              ? lg.GlassSwitch(
                  quality: glassOverride,
                  value: value > .5,
                  useOwnLayer: true,
                  onChanged: (v) {
                    onChanged(v ? 1 : 0);
                    onChangeEnd(v ? 1 : 0);
                  },
                )
              : lg.GlassSlider(
                  quality: glassOverride,
                  value: value,
                  max: max,
                  divisions: divisions,
                  trackHeight: 8,
                  settings: lensSettings,
                  useOwnLayer: true,
                  activeColor: CupertinoColors.activeBlue.resolveFrom(context),
                  onChanged: onChanged,
                  onChangeEnd: onChangeEnd,
                ),
        ),
      );
    },
  );
}

class _ClassicControl extends StatefulWidget {
  const _ClassicControl({
    required this.value,
    required this.max,
    required this.divisions,
    required this.onChanged,
    required this.onChangeEnd,
    this.toggle = false,
  });
  final double value, max;
  final int? divisions;
  final bool toggle;
  final ValueChanged<double> onChanged, onChangeEnd;
  @override
  State<_ClassicControl> createState() => _CapsuleState();
}

class _CapsuleState extends State<_ClassicControl>
    with TickerProviderStateMixin {
  late final AnimationController position = AnimationController(
    vsync: this,
    value: widget.value / widget.max,
  );
  late final AnimationController stretch = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 110),
  );
  bool dragging = false;
  double speed = 0, grab = 0;
  Duration? last;
  bool get reduced => MediaQuery.disableAnimationsOf(context);
  @override
  void dispose() {
    position.dispose();
    stretch.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(_ClassicControl old) {
    super.didUpdateWidget(old);
    if (!dragging && old.value != widget.value) {
      settle(widget.value / widget.max);
    }
  }

  void settle(double target) {
    if (reduced || !widget.toggle) {
      position.value = target;
      return;
    }
    position.animateWith(
      SpringSimulation(
        const SpringDescription(mass: 1, stiffness: 390, damping: 32),
        position.value,
        target,
        position.velocity,
        snapToEnd: true,
      ),
    );
  }

  double quantize(double v) => widget.divisions == null
      ? v.clamp(0.0, 1.0)
      : (v.clamp(0.0, 1.0) * widget.divisions!).round() / widget.divisions!;
  void finish(double v) {
    dragging = false;
    last = null;
    final normalized = quantize(v);
    final result = normalized * widget.max;
    settle(normalized);
    stretch.reverse();
    widget.onChanged(result);
    widget.onChangeEnd(result);
  }

  @override
  Widget build(BuildContext context) {
    final toggle = widget.toggle;
    final blue = CupertinoColors.activeBlue.resolveFrom(context);
    final grey = CupertinoColors.systemGrey4.resolveFrom(context);
    final value = widget.value / widget.max;
    return Semantics(
      toggled: toggle ? value > .5 : null,
      value: toggle ? null : '${(value * 100).round()}%',
      increasedValue: toggle
          ? null
          : '${(quantize(value + 1 / (widget.divisions ?? widget.max)) * 100).round()}%',
      decreasedValue: toggle
          ? null
          : '${(quantize(value - 1 / (widget.divisions ?? widget.max)) * 100).round()}%',
      onIncrease: toggle
          ? null
          : () => finish(value + 1 / (widget.divisions ?? widget.max)),
      onDecrease: toggle
          ? null
          : () => finish(value - 1 / (widget.divisions ?? widget.max)),
      child: SizedBox(
        width: toggle ? 66 : double.infinity,
        height: 46,
        child: LayoutBuilder(
          builder: (context, bounds) {
            final span = (bounds.maxWidth - (toggle ? 42 : 38)).clamp(
              1.0,
              double.infinity,
            );
            double at(double x) =>
                ((x - bounds.maxWidth / 2) / span + .5).clamp(0.0, 1.0);
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapUp: (e) =>
                  finish(toggle ? 1 - value : at(e.localPosition.dx)),
              onHorizontalDragDown: (e) {
                final dx =
                    e.localPosition.dx -
                    bounds.maxWidth / 2 -
                    (position.value - .5) * span;
                grab = toggle || dx.abs() < 20 ? dx : 0;
              },
              onHorizontalDragStart: (e) {
                dragging = true;
                position.stop();
                speed = 0;
                last = e.sourceTimeStamp;
              },
              onHorizontalDragUpdate: (e) {
                final now = e.sourceTimeStamp;
                final dt = now == null || last == null
                    ? 16
                    : (now - last!).inMilliseconds.clamp(4, 60);
                last = now;
                final old = position.value;
                position.value = at(e.localPosition.dx - grab);
                speed = (position.value - old).abs() * 1000 / dt;
                stretch.value = (speed / (toggle ? 6 : 2)).clamp(0.0, 1.0);
                stretch.reverse();
                if (!toggle) {
                  widget.onChanged(quantize(position.value) * widget.max);
                }
              },
              onHorizontalDragEnd: (e) {
                final velocity = e.primaryVelocity ?? 0;
                finish(
                  toggle && velocity.abs() > 300
                      ? (velocity > 0 ? 1 : 0)
                      : position.value,
                );
              },
              onHorizontalDragCancel: () {
                if (!dragging) return;
                dragging = false;
                settle(value);
                if (!toggle) widget.onChangeEnd(widget.value);
              },
              child: AnimatedBuilder(
                animation: Listenable.merge([position, stretch]),
                builder: (context, _) {
                  final p = position.value;
                  // Stretch follows speed, including a tap-triggered spring and a reversal.
                  final motion = reduced
                      ? 0.0
                      : (dragging || !toggle
                            ? stretch.value
                            : (position.velocity.abs() / 8).clamp(0.0, 1.0));
                  final width =
                      (toggle ? 36.0 : 38.0) + motion * (toggle ? 10 : 6);
                  final height =
                      (toggle ? 26.0 : 23.0) - motion * (toggle ? 6 : 3);
                  final center =
                      bounds.maxWidth / 2 +
                      (p - .5) * (toggle ? bounds.maxWidth - width - 6 : span);
                  final rail = toggle ? 32.0 : 8.0;
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        height: rail,
                        decoration: ShapeDecoration(
                          color: toggle
                              ? Color.lerp(
                                  grey,
                                  CupertinoColors.systemGreen.resolveFrom(
                                    context,
                                  ),
                                  p,
                                )
                              : grey,
                          shape: const SmoothCapsule(),
                        ),
                      ),
                      if (!toggle)
                        Positioned(
                          left: 0,
                          width: center,
                          height: rail,
                          child: DecoratedBox(
                            decoration: ShapeDecoration(
                              color: blue,
                              shape: const SmoothCapsule(),
                            ),
                          ),
                        ),
                      Positioned(
                        key: const ValueKey('capsule-thumb'),
                        left: center - width / 2,
                        width: width,
                        height: height,
                        child: const DecoratedBox(
                          decoration: ShapeDecoration(
                            color: CupertinoColors.white,
                            shape: SmoothCapsule(
                              side: BorderSide(
                                width: .5,
                                color: Color(0x12000000),
                              ),
                            ),
                            shadows: [
                              BoxShadow(
                                color: Color(0x30000000),
                                blurRadius: 5,
                                offset: Offset(0, 2),
                              ),
                              BoxShadow(
                                color: Color(0x14000000),
                                blurRadius: 1,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
