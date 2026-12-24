import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

/// The heart and the star of the app. They are the same outlines as the
/// encoder's own masks, so the preview matches the video.
abstract final class ShapePaths {
  static const double _starInner = 0.455;

  /// A heart that fills [box], its tip at the bottom.
  static Path heart(Rect box) => _place(
    Path()
      ..moveTo(0.5, 1)
      ..lineTo(0.4275, 0.92807)
      ..cubicTo(0.17, 0.67357, 0, 0.50572, 0, 0.29973)
      ..cubicTo(0, 0.13188, 0.121, 0, 0.275, 0)
      ..cubicTo(0.362, 0, 0.4455, 0.04414, 0.5, 0.1139)
      ..cubicTo(0.5545, 0.04414, 0.638, 0, 0.725, 0)
      ..cubicTo(0.879, 0, 1, 0.13188, 1, 0.29973)
      ..cubicTo(1, 0.50572, 0.83, 0.67357, 0.5725, 0.92861)
      ..close(),
    box,
  );

  /// A star with five points that fills [box], one point at the top.
  static Path star(Rect box) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final angle = -math.pi / 2 + i * math.pi / 5;
      final radius = i.isEven ? 1.0 : _starInner;
      final point = Offset(math.cos(angle), math.sin(angle)) * radius;
      i == 0
          ? path.moveTo(point.dx, point.dy)
          : path.lineTo(point.dx, point.dy);
    }
    path.close();
    final bounds = path.getBounds();
    return _place(
      path.transform(
        _matrix(
          1 / bounds.width,
          1 / bounds.height,
          -bounds.left / bounds.width,
          -bounds.top / bounds.height,
        ),
      ),
      box,
    );
  }

  static Path _place(Path unit, Rect box) =>
      unit.transform(_matrix(box.width, box.height, box.left, box.top));

  static Float64List _matrix(double sx, double sy, double dx, double dy) =>
      Float64List.fromList([
        sx, 0, 0, 0, //
        0, sy, 0, 0,
        0, 0, 1, 0,
        dx, dy, 0, 1,
      ]);
}
