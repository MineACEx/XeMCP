import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';

/// Two mirrored cubic Béziers per corner. The first three points at
/// each straight edge are collinear, giving zero endpoint curvature.
/// Reflection preserves curvature and the shared diagonal tangent.
class G2RoundedRectangleBorder extends ShapeBorder {
  const G2RoundedRectangleBorder({
    this.radius = 0,
    this.side = BorderSide.none,
  });

  final double radius;
  final BorderSide side;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.width);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect.deflate(side.width), textDirection: textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final r = radius.clamp(0.0, rect.shortestSide / 2);
    if (r <= 0) return Path()..addRect(rect);
    final path = Path();
    // Incoming and outgoing unit vectors define each corner's local axes.
    void corner(Offset vertex, Offset incoming, Offset outgoing) {
      final u = incoming * r;
      final v = outgoing * r;
      final start = vertex - u;
      final a = vertex - u * .69;
      final b = vertex - u * .46;
      final mid = vertex + (v - u) * .23;
      final c = vertex + v * .46;
      final d = vertex + v * .69;
      final end = vertex + v;
      path
        ..lineTo(start.dx, start.dy)
        ..cubicTo(a.dx, a.dy, b.dx, b.dy, mid.dx, mid.dy)
        ..cubicTo(c.dx, c.dy, d.dx, d.dy, end.dx, end.dy);
    }

    const right = Offset(1, 0);
    const down = Offset(0, 1);
    path.moveTo(rect.left + r, rect.top);
    corner(rect.topRight, right, down);
    corner(rect.bottomRight, down, -right);
    corner(rect.bottomLeft, -right, -down);
    corner(rect.topLeft, -down, right);
    return path..close();
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none || side.width == 0) return;
    canvas.drawPath(
      getOuterPath(rect, textDirection: textDirection),
      side.toPaint(),
    );
  }

  @override
  ShapeBorder scale(double t) =>
      G2RoundedRectangleBorder(radius: radius * t, side: side.scale(t));
}

/// A stadium with a short G2 transition at each line-to-arc junction.
/// The four cubics start flat and meet the original circle at curvature 1/r.
class SmoothCapsule extends StadiumBorder {
  const SmoothCapsule({super.side});
  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final r = rect.height / 2;
    if (r <= 0 || rect.width <= rect.height * 1.2) {
      return super.getOuterPath(rect, textDirection: textDirection);
    }
    // Extend the curvature ramp on long pills without crossing the centre
    // when a switch thumb compresses.
    final stretch = math.min(1.0, (rect.width - rect.height) / (r * 1.08));
    final angle = .78 * stretch;
    final x = math.sin(angle) * r, y = (1 - math.cos(angle)) * r;
    final b = math.tan(angle / 2) * r;
    final a = b - 1.5 * b * b / x;
    final d = r * .50 * stretch;
    final l = rect.left + r, h = rect.right - r, t = rect.top, k = rect.bottom;
    final right = Rect.fromCircle(center: Offset(h, rect.center.dy), radius: r);
    final left = Rect.fromCircle(center: Offset(l, rect.center.dy), radius: r);
    return Path()
      ..moveTo(l + d, t)
      ..lineTo(h - d, t)
      ..cubicTo(h + a, t, h + b, t, h + x, t + y)
      ..arcTo(right, angle - math.pi / 2, math.pi / 2 - angle, false)
      ..arcTo(right, 0, math.pi / 2 - angle, false)
      ..cubicTo(h + b, k, h + a, k, h - d, k)
      ..lineTo(l + d, k)
      ..cubicTo(l - a, k, l - b, k, l - x, k - y)
      ..arcTo(left, math.pi / 2 + angle, math.pi / 2 - angle, false)
      ..arcTo(left, math.pi, math.pi / 2 - angle, false)
      ..cubicTo(l - b, t, l - a, t, l + d, t)
      ..close();
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect.deflate(side.width));
}

class CardCorners extends InheritedWidget {
  const CardCorners({super.key, required this.liquid, required super.child});
  final bool liquid;
  static bool isModern(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CardCorners>()?.liquid == true;

  static G2RoundedRectangleBorder shape(
    BuildContext context, {
    double classic = 18,
    double modern = 30,
  }) {
    return G2RoundedRectangleBorder(
      radius: isModern(context) ? modern : classic,
    );
  }

  @override
  bool updateShouldNotify(CardCorners oldWidget) => liquid != oldWidget.liquid;
}
