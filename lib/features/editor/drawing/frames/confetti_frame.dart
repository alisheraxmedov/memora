import 'dart:math' as math;

import 'package:flutter/painting.dart';

import 'frame_art.dart';

/// Coloured paper all around the photo and never on it, for a birthday or another feast.
class ConfettiFrame extends FrameArt {
  const ConfettiFrame();

  static const double _margin = 0.1;

  /// How far from the edge the middle of a piece may be.
  static const double _depth = 0.055;

  /// How many pieces there are for each unit of the frame's edge.
  static const int _density = 26;
  static const List<Color> _colors = [
    Color(0xFFFF5A5F),
    Color(0xFFFFC93C),
    Color(0xFF2EC4B6),
    Color(0xFF4D7CFE),
    Color(0xFFB15DFF),
    Color(0xFFFF8E3C),
  ];

  @override
  bool get hasBackdrop => true;

  @override
  RRect window(Size size) {
    final unit = FrameArt.unit(size);
    return FrameArt.inset(size, unit * _margin, unit * 0.045);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final unit = FrameArt.unit(size);
    paintBody(canvas, size, Paint()..color = const Color(0xA6FFFCF5));
    paintInnerShadow(canvas, size);
    final random = math.Random(7);
    final edge = Path()..addRect(Offset.zero & size);
    for (final metric in edge.computeMetrics()) {
      final count = (metric.length / unit * _density).round();
      for (var i = 0; i < count; i++) {
        final tangent = metric.getTangentForOffset(metric.length * i / count)!;
        final depth = random.nextDouble() * _depth;
        final inside = Offset(-tangent.vector.dy, tangent.vector.dx);
        _paintPiece(
          canvas,
          tangent.position + inside * unit * depth,
          unit * (0.014 + random.nextDouble() * 0.014),
          random.nextDouble() * math.pi,
          _colors[random.nextInt(_colors.length)],
          random.nextInt(3),
        );
      }
    }
  }

  static void _paintPiece(
    Canvas canvas,
    Offset at,
    double side,
    double angle,
    Color color,
    int kind,
  ) {
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..rotate(angle);
    final paint = Paint()..color = color;
    switch (kind) {
      case 0:
        canvas.drawCircle(Offset.zero, side * 0.55, paint);
      case 1:
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: side * 1.6,
            height: side * 0.8,
          ),
          paint,
        );
      default:
        canvas.drawPath(
          Path()
            ..moveTo(-side * 1.4, 0)
            ..quadraticBezierTo(-side * 0.7, -side, 0, 0)
            ..quadraticBezierTo(side * 0.7, side, side * 1.4, 0),
          paint
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = side * 0.4,
        );
    }
    canvas.restore();
  }
}
