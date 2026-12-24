import 'dart:math' as math;

import 'package:flutter/painting.dart';

import 'frame_art.dart';

/// Flowers and leaves in the corners of a light frame.
class FlowerFrame extends FrameArt {
  const FlowerFrame();

  static const double _margin = 0.125;
  static const Color _leaf = Color(0xFF6E9A6B);
  static const Color _darkLeaf = Color(0xFF3F6F52);
  static const Color _middle = Color(0xFFF7C948);

  /// Where each flower is, counted from its corner towards the middle, its
  /// radius and its petals. All in parts of the unit.
  static const List<(double, double, double, Color)> _bunch = [
    (0.066, 0.066, 0.072, Color(0xFFF08A9B)),
    (0.197, 0.06, 0.054, Color(0xFFFFF4EC)),
    (0.06, 0.2, 0.054, Color(0xFFFFC7A8)),
    (0.292, 0.06, 0.038, Color(0xFFE86A7E)),
    (0.06, 0.298, 0.04, Color(0xFFFFF4EC)),
    (0.364, 0.056, 0.028, Color(0xFFB79CE0)),
  ];

  @override
  bool get hasBackdrop => true;

  @override
  RRect window(Size size) {
    final unit = FrameArt.unit(size);
    return FrameArt.inset(size, unit * _margin, unit * 0.03);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final unit = FrameArt.unit(size);
    paintBody(canvas, size, Paint()..color = const Color(0xB3FAF3E7));
    paintInnerShadow(canvas, size);
    canvas.drawRRect(
      FrameArt.inset(size, unit * _margin * 0.3, unit * 0.04),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = unit * 0.004
        ..color = const Color(0xFFC7B48E),
    );
    _paintCorner(canvas, unit, Offset.zero, 1, 1, 1);
    _paintCorner(canvas, unit, size.bottomRight(Offset.zero), -1, -1, 1);
    _paintCorner(canvas, unit, size.topRight(Offset.zero), -1, 1, 0.62);
    _paintCorner(canvas, unit, size.bottomLeft(Offset.zero), 1, -1, 0.62);
  }

  static void _paintCorner(
    Canvas canvas,
    double unit,
    Offset corner,
    double toRight,
    double toBottom,
    double scale,
  ) {
    canvas
      ..save()
      ..translate(corner.dx, corner.dy)
      ..scale(toRight * scale, toBottom * scale);
    for (final (x, y, angle, color) in const [
      (0.43, 0.06, 0.1, _leaf),
      (0.33, 0.032, -0.2, _darkLeaf),
      (0.255, 0.09, 0.12, _leaf),
      (0.135, 0.022, 0.1, _darkLeaf),
      (0.06, 0.375, 1.45, _leaf),
      (0.09, 0.262, 1.5, _darkLeaf),
      (0.022, 0.135, 1.5, _leaf),
    ]) {
      _paintLeaf(canvas, Offset(x, y) * unit, unit * 0.13, angle, color);
    }
    for (final (i, (x, y, radius, color)) in _bunch.indexed) {
      _paintFlower(canvas, Offset(x, y) * unit, unit * radius, i * 0.5, color);
    }
    canvas.restore();
  }

  static void _paintLeaf(
    Canvas canvas,
    Offset center,
    double length,
    double angle,
    Color color,
  ) {
    final half = length / 2;
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(angle)
      ..drawPath(
        Path()
          ..moveTo(-half, 0)
          ..quadraticBezierTo(0, -half * 0.62, half, 0)
          ..quadraticBezierTo(0, half * 0.62, -half, 0),
        Paint()..color = color,
      )
      ..drawLine(
        Offset(-half * 0.9, 0),
        Offset(half * 0.8, 0),
        Paint()
          ..color = const Color(0x59FFFFFF)
          ..strokeWidth = length * 0.02,
      )
      ..restore();
  }

  static void _paintFlower(
    Canvas canvas,
    Offset center,
    double radius,
    double turn,
    Color color,
  ) {
    final petal = Rect.fromCenter(
      center: Offset(0, -radius * 0.56),
      width: radius * 0.86,
      height: radius * 0.98,
    );
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..drawCircle(
        Offset(0, radius * 0.08),
        radius * 0.9,
        Paint()
          ..color = const Color(0x40000000)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.12),
      )
      ..rotate(turn);
    final shade = Color.lerp(color, const Color(0xFF8A3A4A), 0.35)!;
    for (var i = 0; i < 5; i++) {
      canvas
        ..rotate(2 * math.pi / 5)
        ..drawOval(
          petal,
          Paint()
            ..shader = RadialGradient(
              center: Alignment.bottomCenter,
              radius: 1.1,
              colors: [shade, color],
            ).createShader(petal),
        );
    }
    canvas
      ..drawCircle(Offset.zero, radius * 0.24, Paint()..color = _middle)
      ..restore();
  }
}
