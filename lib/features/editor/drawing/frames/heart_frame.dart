import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../shape_paths.dart';
import 'frame_art.dart';

/// Hearts all around the photo.
class HeartFrame extends FrameArt {
  const HeartFrame();

  static const double _margin = 0.115;
  static const double _gap = 0.085;
  static const List<Color> _colors = [
    Color(0xFFE8335E),
    Color(0xFFFF8FAB),
    Color(0xFFFFFFFF),
    Color(0xFFC9184A),
    Color(0xFFFF5C8A),
  ];

  @override
  bool get hasBackdrop => true;

  @override
  RRect window(Size size) {
    final unit = FrameArt.unit(size);
    return FrameArt.inset(size, unit * _margin, unit * 0.06);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final unit = FrameArt.unit(size);
    final box = Offset.zero & size;
    paintBody(
      canvas,
      size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0x99FFC2D4), Color(0x99FF9EBB), Color(0x99FFD6E2)],
        ).createShader(box),
    );
    paintInnerShadow(canvas, size);
    final random = math.Random(14);
    final line = Path()..addRect(box.deflate(unit * _margin / 2));
    for (final metric in line.computeMetrics()) {
      final count = (metric.length / (unit * _gap)).round();
      for (var i = 0; i < count; i++) {
        final at = metric
            .getTangentForOffset(metric.length * i / count)!
            .position;
        final side = unit * (0.05 + random.nextDouble() * 0.03);
        final spread = unit * 0.016;
        _paintHeart(
          canvas,
          at.translate(
            (random.nextDouble() - 0.5) * spread,
            (random.nextDouble() - 0.5) * spread,
          ),
          side,
          (random.nextDouble() - 0.5) * 0.9,
          _colors[i % _colors.length],
        );
      }
    }
  }

  static void _paintHeart(
    Canvas canvas,
    Offset center,
    double side,
    double angle,
    Color color,
  ) {
    final box = Rect.fromCenter(
      center: Offset.zero,
      width: side,
      height: side * 0.92,
    );
    final heart = ShapePaths.heart(box);
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(angle)
      ..drawPath(
        heart.shift(Offset(0, side * 0.05)),
        Paint()
          ..color = const Color(0x4D7A0024)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, side * 0.05),
      )
      ..drawPath(heart, Paint()..color = color)
      ..drawOval(
        Rect.fromCenter(
          center: Offset(-side * 0.22, -side * 0.2),
          width: side * 0.2,
          height: side * 0.13,
        ),
        Paint()..color = const Color(0x80FFFFFF),
      )
      ..restore();
  }
}
