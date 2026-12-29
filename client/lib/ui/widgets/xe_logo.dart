import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:cupertino_ui/cupertino_ui.dart';

/// The XeMCP app mark (reflective plate with the gradient launcher glyph).
class XeLogo extends StatelessWidget {
  const XeLogo({super.key, this.size = 44});

  final double size;

  @override
  Widget build(BuildContext context) {
    final night = CupertinoTheme.brightnessOf(context) == Brightness.dark;
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * .205),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0, .018, .09, .56, .94, .985, 1],
          colors: night
              ? const [
                  Color(0xFF989BA7),
                  Color(0xFF484B56),
                  Color(0xFF252732),
                  Color(0xFF1C1D26),
                  Color(0xFF151620),
                  Color(0xFF383A45),
                  Color(0xFF888B96),
                ]
              : const [
                  Color(0xFFFFFFFF),
                  Color(0xFFF9FAFC),
                  Color(0xFFE6E8ED),
                  Color(0xFFE2E4E9),
                  Color(0xFFDADDE4),
                  Color(0xFFF4F5F9),
                  Color(0xFFFFFFFF),
                ],
        ),
        borderRadius: BorderRadius.circular(size * 0.26),
        boxShadow: [
          BoxShadow(
            color: const Color(0x330A1324),
            blurRadius: size * 0.22,
            offset: Offset(0, size * 0.06),
          ),
        ],
      ),
      child: XeMark(night: night),
    );
  }
}

/// Ring and arrow use the same 800-unit coordinates as the Android vector.
class XeMark extends StatelessWidget {
  const XeMark({
    super.key,
    this.turns = 0,
    this.insertion = 1,
    this.inverse = false,
    this.night = false,
  });
  final double turns, insertion;
  final bool inverse, night;
  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: XeMarkPainter(
      turns: turns,
      insertion: insertion,
      inverse: inverse,
      night: night,
    ),
    child: const SizedBox.expand(),
  );
}

class XeMarkPainter extends CustomPainter {
  const XeMarkPainter({
    this.turns = 0,
    this.insertion = 1,
    this.inverse = false,
    this.night = false,
  });
  final double turns, insertion;
  final bool inverse, night;
  static const center = Offset(400, 400);
  static final ring = Path()
    ..moveTo(400, 242)
    ..arcTo(
      Rect.fromCircle(center: center, radius: 158),
      -math.pi / 2,
      -3 * math.pi / 2,
      false,
    )
    ..lineTo(506, 400)
    ..arcTo(
      Rect.fromCircle(center: center, radius: 106),
      0,
      3 * math.pi / 2,
      false,
    )
    ..close();
  static final arrow = Path()
    ..moveTo(444, 248)
    ..lineTo(552, 248)
    ..lineTo(552, 356)
    ..lineTo(506, 356)
    ..lineTo(506, 326)
    ..lineTo(461, 371)
    ..lineTo(429, 339)
    ..lineTo(474, 294)
    ..lineTo(444, 294)
    ..close();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(size.shortestSide / 316);
    final colors = inverse
        ? const [Color(0xFFFFFFFF), Color(0xFFB7E7FF)]
        : night
        ? const [Color(0xFF82E6FF), Color(0xFFB59AFF)]
        : const [Color(0xFF58D5FF), Color(0xFF8966FF)];
    final paint = Paint()
      ..shader = ui.Gradient.linear(
        const Offset(250, 250),
        const Offset(550, 550),
        colors,
      );
    canvas.save();
    canvas.rotate(2 * math.pi * turns);
    canvas.translate(-400, -400);
    canvas.drawPath(ring, paint);
    canvas.restore();
    if (insertion > 0) {
      final offset = (1 - insertion) * 103;
      canvas.translate(-400 - offset, -400 + offset);
      final scale = .42 + .58 * insertion;
      canvas.translate(490 * (1 - scale), 310 * (1 - scale));
      canvas.scale(scale);
      if (inverse) {
        paint.shader = ui.Gradient.linear(
          const Offset(444, 350),
          const Offset(540, 248),
          const [Color(0xFF91CCFF), Color(0xFFFFFFFF)],
        );
      }
      paint.color = CupertinoColors.white.withValues(
        alpha: (insertion * 2).clamp(0, 1),
      );
      canvas.drawPath(arrow, paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(XeMarkPainter old) =>
      old.turns != turns ||
      old.insertion != insertion ||
      old.inverse != inverse ||
      old.night != night;
}
