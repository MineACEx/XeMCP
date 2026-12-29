import 'g2_shape.dart';
import 'app_icon.dart';

import 'dart:async';

import '../../core/app_theme.dart';

import 'package:flutter/gestures.dart';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart' show PredictiveBackEvent, SwipeEdge;

/// iOS-style page route (Cupertino slide + edge swipe) that also understands
/// Android 14+ predictive back events: the system back gesture drives the same
/// Cupertino slide animation frame-by-frame and can be cancelled mid-swipe.
class AppRoute<T> extends CupertinoPageRoute<T> {
  AppRoute({required super.builder, super.settings});

  // The public proxy animation may be completed while the route is offstage
  // for its first layout. Observe the actual transition for deferred work.
  Animation<double>? get entrance => controller?.view;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 320);
  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 270);
  void previewStalledGesture() {
    controller!.animateBack(
      .84,
      duration: const Duration(milliseconds: 145),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void handleCommitBackGesture() => _settle(true);

  @override
  void handleCancelBackGesture() => _settle(false);

  // Keep the gesture active while settling, so the transition never remaps
  // the current position through a second curve or rewinds to the start.
  void _settle(bool commit) {
    final nav = navigator!;
    final animation = controller!;
    final current = animation.value;
    if (!isCurrent) {
      nav.didStopUserGesture();
      return;
    }
    if (commit) nav.pop();
    final distance = commit ? current : 1 - current;
    final duration = Duration(milliseconds: (110 + 180 * distance).round());
    final future = commit
        ? animation.animateBack(
            0,
            duration: duration,
            curve: Curves.easeOutCubic,
          )
        : animation.animateTo(
            1,
            duration: duration,
            curve: Curves.easeOutCubic,
          );
    future.whenCompleteOrCancel(() {
      if (nav.mounted) nav.didStopUserGesture();
    });
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return _PredictiveBackObserver(
      route: this,
      // On Android the system owns the edge. A second Cupertino edge
      // recognizer can start a competing drag before the OS takes over.
      child: defaultTargetPlatform == TargetPlatform.android
          ? _FloatingPage(
              motion: animation.drive(_PageMotion(this)),
              secondary: secondaryAnimation,
              child: child,
            )
          : super.buildTransitions(
              context,
              animation,
              secondaryAnimation,
              child,
            ),
    );
  }
}

// Keep the shadow outside the moving clip, in the same coordinate space.
// A separate secondary slide gives the underlying page its parallax.
class _FloatingPage extends StatelessWidget {
  const _FloatingPage({
    required this.motion,
    required this.secondary,
    required this.child,
  });
  final Animation<double> motion, secondary;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final direction = Directionality.of(context);
    return SlideTransition(
      textDirection: direction,
      position: secondary.drive(
        Tween(begin: Offset.zero, end: const Offset(-1 / 3, 0)),
      ),
      child: SlideTransition(
        textDirection: direction,
        position: motion.drive(
          Tween(begin: const Offset(1, 0), end: Offset.zero),
        ),
        child: AnimatedBuilder(
          animation: motion,
          child: RepaintBoundary(child: child),
          builder: (context, content) {
            final reveal = Curves.easeOut.transform(
              ((1 - motion.value) * 12).clamp(0.0, 1.0),
            );
            final shape = G2RoundedRectangleBorder(radius: 46 * reveal);
            return DecoratedBox(
              decoration: ShapeDecoration(
                shape: shape,
                shadows: reveal == 0
                    ? null
                    : [
                        BoxShadow(
                          color: const Color(0xFF000000)
                              .withValues(alpha: .23 * reveal),
                          blurRadius: 26,
                          offset: const Offset(0, 5),
                        ),
                        BoxShadow(
                          color: const Color(0xFF000000)
                              .withValues(alpha: .12 * reveal),
                          blurRadius: 5,
                        ),
                      ],
              ),
              child: ClipPath(
                clipBehavior: reveal == 0 ? Clip.none : Clip.antiAlias,
                clipper: ShapeBorderClipper(shape: shape),
                child: content,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _PageMotion extends Animatable<double> {
  _PageMotion(this.route);
  final PageRoute<dynamic> route;
  @override
  double transform(double value) {
    if (route.popGestureInProgress) return value;
    return route.animation?.status == AnimationStatus.reverse
        ? Curves.easeOutCubic.flipped.transform(value)
        : Curves.easeOutCubic.transform(value);
  }
}

class _PredictiveBackObserver extends StatefulWidget {
  const _PredictiveBackObserver({required this.route, required this.child});

  final PageRoute<dynamic> route;
  final Widget child;

  @override
  State<_PredictiveBackObserver> createState() =>
      _PredictiveBackObserverState();
}

class _PredictiveBackObserverState extends State<_PredictiveBackObserver>
    with WidgetsBindingObserver {
  bool _active = false;

  PageRoute<dynamic> get _route => widget.route;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    _preview?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Timer? _preview;
  double? _startX;
  bool _moved = false;
  // Track displacement from touch-down, independent of the OEM edge inset.
  double _effectiveProgress(PredictiveBackEvent event) {
    final x = event.touchOffset?.dx;
    final origin = _startX;
    final width = View.of(context).physicalSize.width;
    if (x == null || origin == null || width <= 0) {
      return event.progress.clamp(0.0, 1.0);
    }
    final dx = event.swipeEdge == SwipeEdge.right ? origin - x : x - origin;
    if (dx.abs() > 0.5) _moved = true;
    if (!_moved && event.progress > 0) return event.progress.clamp(0.0, 1.0);
    return (dx / width).clamp(0.0, 1.0);
  }

  @override
  bool handleStartBackGesture(PredictiveBackEvent backEvent) {
    if (!mounted ||
        backEvent.isButtonEvent ||
        !_route.isCurrent ||
        !_route.popGestureEnabled) {
      return false;
    }
    _active = true;
    _moved = false;
    _startX = backEvent.touchOffset?.dx;
    _route.handleStartBackGesture(
      progress: 1.0 - _effectiveProgress(backEvent),
    );
    // Some ROMs only emit the initial coordinate. Keep their own arrow
    // and show a small peek until the OS commits or cancels.
    if (!MediaQuery.disableAnimationsOf(context)) {
      _preview = Timer(const Duration(milliseconds: 60), () {
        if (_active && _route.isCurrent && _route.animation!.value == 1) {
          (_route as AppRoute<dynamic>).previewStalledGesture();
        }
      });
    }
    return true;
  }

  @override
  void handleUpdateBackGestureProgress(PredictiveBackEvent backEvent) {
    if (!_active || !_route.isCurrent) return;
    final progress = _effectiveProgress(backEvent);
    if (progress == 0 && !_moved && _preview != null) return;
    _preview?.cancel();
    _preview = null;
    _route.handleUpdateBackGestureProgress(progress: 1 - progress);
  }

  @override
  void handleCancelBackGesture() {
    if (!_active) return;
    _preview?.cancel();
    _preview = null;
    _active = false;
    _route.handleCancelBackGesture();
  }

  @override
  void handleCommitBackGesture() {
    if (!_active) return;
    _preview?.cancel();
    _preview = null;
    _active = false;
    _route.handleCommitBackGesture();
  }

  @override
  Widget build(BuildContext context) {
    if (defaultTargetPlatform != TargetPlatform.android) return widget.child;
    final width = MediaQuery.sizeOf(context).width;
    return Stack(
      fit: StackFit.expand,
      children: [
        RawGestureDetector(
          gestures: {
            _EdgeDrag: GestureRecognizerFactoryWithHandlers<_EdgeDrag>(
              _EdgeDrag.new,
              (r) {
                r.allowed = (x) =>
                    !AppTheme.instance.systemBack &&
                    !_active &&
                    _route.isCurrent &&
                    _route.popGestureEnabled &&
                    (x <= 30 || x >= width - 30) &&
                    MediaQuery.viewInsetsOf(context).bottom == 0;
                r.onStart = (e) {
                  if (_active ||
                      !_route.isCurrent ||
                      !_route.popGestureEnabled) {
                    return;
                  }
                  setState(() {
                    _local = true;
                    _y = e.globalPosition.dy;
                  });
                  _distance = 0;
                  _sign = e.globalPosition.dx > width / 2 ? -1 : 1;
                  _route.handleStartBackGesture(progress: 1);
                };
                r.onUpdate = (e) {
                  if (!_local) return;
                  setState(() {
                    _distance = (_distance + _sign * e.delta.dx).clamp(
                      0.0,
                      width,
                    );
                    _y = e.globalPosition.dy;
                  });
                  _route.handleUpdateBackGestureProgress(
                    progress: 1 - _distance / width,
                  );
                };
                r.onEnd = (e) {
                  if (!_local) return;
                  setState(() => _local = false);
                  final velocity = (e.primaryVelocity ?? 0) * _sign;
                  if (velocity > 500 ||
                      (velocity > -400 && _distance > width * .22)) {
                    _route.handleCommitBackGesture();
                  } else {
                    _route.handleCancelBackGesture();
                  }
                };
                r.onCancel = () {
                  if (!_local) return;
                  setState(() => _local = false);
                  _route.handleCancelBackGesture();
                };
              },
            ),
          },
          child: widget.child,
        ),
        if (_local)
          Positioned(
            top: (_y - 20).clamp(0.0, MediaQuery.sizeOf(context).height - 40),
            left: _sign > 0 ? 6 + (_distance * .12).clamp(0.0, 18.0) : null,
            right: _sign < 0 ? 6 + (_distance * .12).clamp(0.0, 18.0) : null,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xCC202126),
                ),
                child: SizedBox.square(
                  dimension: 40,
                  child: AppIcon(
                    _sign > 0
                        ? CupertinoIcons.chevron_left
                        : CupertinoIcons.chevron_right,
                    color: CupertinoColors.white,
                    size: 21,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  double _y = 0;
  bool _local = false;
  double _distance = 0, _sign = 1;
}

class _EdgeDrag extends HorizontalDragGestureRecognizer {
  late bool Function(double) allowed;
  @override
  bool isPointerAllowed(PointerEvent event) =>
      allowed(event.position.dx) && super.isPointerAllowed(event);
}
