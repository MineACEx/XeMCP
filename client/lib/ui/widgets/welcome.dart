import 'type_weight.dart';
import '../../core/app_locale.dart';

import 'dart:ui' show lerpDouble;

import 'package:cupertino_ui/cupertino_ui.dart';

import 'palette.dart';
import 'xe_logo.dart';

class Welcome extends StatelessWidget {
  const Welcome({super.key, required this.animation, this.paintTide = true});
  final bool paintTide;
  final Animation<double> animation;
  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.paddingOf(context);
    final paper = pageBackground(context);
    return LayoutBuilder(
      builder: (context, bounds) {
        final w = bounds.maxWidth, h = bounds.maxHeight;
        final usable = h - inset.top - inset.bottom - 106;
        final compact = usable < 400;
        final edge = inset.top + usable * (compact ? .47 : .61);
        return AnimatedBuilder(
          animation: animation,
          builder: (context, _) {
            double part(double start, double end, Curve curve) =>
                Interval(start, end, curve: curve).transform(animation.value);
            final appear = part(0, .13, Curves.easeOut);
            final spin = part(.015, .345, const Cubic(.42, 0, .18, 1));
            final insert = part(.345, .495, Curves.easeOutBack);
            final name = part(.48, .64, Curves.easeOutCubic);
            final lift = part(.66, .965, const Cubic(.46, 0, .14, 1));
            final panel = part(.64, .94, Curves.linear);
            final copy = part(.915, 1, Curves.easeOutCubic);
            final side = lerpDouble(72, 32, lift)! * (.8 + .2 * appear);
            final scale = lerpDouble(1, .58, lift)!;
            final left = lerpDouble((w - side - 154 * name) / 2, 24, lift)!;
            final top = lerpDouble(
              (h - side) / 2,
              inset.top + (compact ? 7 : 28),
              lift,
            )!;
            return Stack(
              fit: StackFit.expand,
              children: [
                if (paintTide) CustomPaint(painter: _Tide(panel, edge, paper)),
                Positioned(
                  left: left,
                  top: top,
                  width: side,
                  height: side,
                  child: Opacity(
                    opacity: appear,
                    child: XeMark(
                      turns: spin,
                      insertion: insert,
                      inverse: true,
                    ),
                  ),
                ),
                Positioned(
                  left: left + side + 16 * scale,
                  top: top - 4,
                  height: side + 8,
                  width: 148 * scale,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: ClipRect(
                      child: Align(
                        widthFactor: name,
                        alignment: Alignment.centerLeft,
                        child: Opacity(
                          opacity: name,
                          child: FittedBox(
                            alignment: Alignment.centerLeft,
                            child: SizedBox(
                              width: 148,
                              child: Text(
                                'XeMCP',
                                maxLines: 1,
                                softWrap: false,
                                textScaler: TextScaler.noScaling,
                                style: TextStyle(
                                  fontSize: 39,
                                  letterSpacing: -1.3,
                                  fontWeight: FontWeight.w700,
                                  color: CupertinoColors.white,
                                ).withAppWeight(context),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 28,
                  right: 28,
                  top: edge + (compact ? 10 : 32) + 24 * (1 - copy),
                  bottom: inset.bottom + 105,
                  child: Opacity(
                    opacity: copy,
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tr(context, '连接你的设备'),
                            style: TextStyle(
                              fontSize: compact ? 24 : 32,
                              letterSpacing: -.6,
                              fontWeight: FontWeight.w700,
                              color: headingInk(context),
                            ).withAppWeight(context),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            tr(context, '通过云端中继连接 AI 客户端，\n配对后即可安全地查询与控制这台设备。'),
                            style: TextStyle(
                              fontSize: 16,
                              height: 1.45,
                              color: CupertinoColors.secondaryLabel.resolveFrom(
                                context,
                              ),
                            ).withAppWeight(context),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

/// Paint outside the PageView so the wave never meets a moving hard clip.
class WelcomeBackdrop extends StatelessWidget {
  const WelcomeBackdrop({
    super.key,
    required this.animation,
    required this.pages,
  });
  final Animation<double> animation;
  final PageController pages;
  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.paddingOf(context);
    final paper = pageBackground(context);
    return LayoutBuilder(
      builder: (context, bounds) {
        final usable = bounds.maxHeight - inset.vertical - 106;
        final edge = inset.top + usable * (usable < 400 ? .47 : .61);
        return AnimatedBuilder(
          animation: Listenable.merge([animation, pages]),
          builder: (context, _) {
            final p = pages.hasClients && pages.position.hasContentDimensions
                ? (pages.page ?? 0).clamp(0.0, 1.0)
                : 0.0;
            if (p == 1) return const SizedBox.shrink();
            final progress = const Interval(
              .64,
              .94,
            ).transform(animation.value);
            return CustomPaint(
              painter: _Tide(progress, edge, paper),
              foregroundPainter: _WaveFade(
                p,
                paper,
                Directionality.of(context),
              ),
            );
          },
        );
      },
    );
  }
}

class _WaveFade extends CustomPainter {
  const _WaveFade(this.page, this.paper, this.direction);
  final double page;
  final Color paper;
  final TextDirection direction;
  @override
  void paint(Canvas canvas, Size size) {
    if (page == 0) return;
    final cut = 1 - page;
    final gradient = LinearGradient(
      begin: AlignmentDirectional.centerStart,
      end: AlignmentDirectional.centerEnd,
      colors: [
        paper.withValues(alpha: page * page),
        paper.withValues(alpha: page * page),
        paper.withValues(alpha: 1 - cut * cut),
        paper.withValues(alpha: 1 - cut * cut),
      ],
      stops: [0, (cut - .34).clamp(0, 1), (cut + .34).clamp(0, 1), 1],
    );
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = gradient.createShader(
          Offset.zero & size,
          textDirection: direction,
        ),
    );
  }

  @override
  bool shouldRepaint(_WaveFade old) =>
      old.page != page || old.paper != paper || old.direction != direction;
}

class _Tide extends CustomPainter {
  const _Tide(this.progress, this.edge, this.paper);
  final double progress, edge;
  final Color paper;
  static const layers = [
    [Color(0xFF111C68), Color(0xFF242682)],
    [Color(0xFF2931A6), Color(0xFF415EF0)],
    [Color(0xFF3957EA), Color(0xFF38BDF5)],
    [Color(0xFF58CCFC), Color(0xFF9079FF)],
    [Color(0xFF8063ED), Color(0xFFB9CEFF)],
  ];
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final paint = Paint()..color = const Color(0xFF3945CD);
    canvas.drawRect(Offset.zero & size, paint);
    if (progress == 0) return;
    for (int i = 0; i <= layers.length; i++) {
      // Stagger in time, then ease each layer from rest independently.
      final delay = i * .035;
      final u = ((progress - delay) / (1 - delay)).clamp(0.0, 1.0);
      final t = u * u * (3 - 2 * u);
      if (t == 0) continue;
      // Keep the highest point below the viewport at the first frame.
      final initialTilt = edge * .65;
      final y = lerpDouble(h + initialTilt + 1, edge * (.21 + i * .158), t)!;
      final d = (i.isEven ? 1 : -1) * edge * .12 * t;
      final tilt = initialTilt * (1 - t);
      final path = Path()
        ..moveTo(0, y + d * .4 - tilt)
        ..cubicTo(
          w * .35,
          y + d - tilt,
          w * .66,
          y - d * 1.4 + tilt,
          w,
          y - d * .36 + tilt,
        )
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close();
      if (i == layers.length) {
        paint.shader = null;
        paint.color = paper;
      } else {
        paint.shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: layers[i],
        ).createShader(Rect.fromLTWH(0, y - edge * .1, w, edge * .32));
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_Tide old) =>
      old.progress != progress || old.edge != edge || old.paper != paper;
}
