import 'dart:math' as math;
import 'dart:ui';

import '../domain/entities/pendulum_layout.dart';
import '../domain/entities/photo_animation.dart';
import '../domain/entities/shape_reveal_layout.dart';
import '../domain/entities/slideshow_moment.dart';
import 'shape_paths.dart';

/// The part of a frame where the new photo is already seen.
abstract final class RevealPaths {
  /// Null when [animation] does not uncover the new photo piece by piece.
  static Path? of(PhotoAnimation animation, SlideshowMoment moment, Size size) {
    final center = size.center(Offset.zero);
    final progress = moment.progress;
    return switch (animation) {
      PhotoAnimation.circle =>
        Path()..addOval(
          Rect.fromCircle(center: center, radius: center.distance * progress),
        ),
      PhotoAnimation.heart => ShapePaths.heart(
        _shapeBox(animation, progress, size),
      ),
      PhotoAnimation.star => ShapePaths.star(
        _shapeBox(animation, progress, size),
      ),
      PhotoAnimation.clock => _sector(progress, size),
      PhotoAnimation.pendulum => _besidePendulum(moment.time, size),
      _ => null,
    };
  }

  static Rect _shapeBox(
    PhotoAnimation animation,
    double progress,
    Size size,
  ) => Rect.fromCenter(
    center: size.center(Offset.zero),
    width: size.longestSide * ShapeRevealLayout.fullSide(animation) * progress,
    height: size.longestSide * ShapeRevealLayout.fullSide(animation) * progress,
  );

  /// Opens like the hand of a clock, from twelve.
  static Path _sector(double progress, Size size) {
    if (progress >= 1) return Path()..addRect(Offset.zero & size);
    final center = size.center(Offset.zero);
    return Path()
      ..moveTo(center.dx, center.dy)
      ..arcTo(
        Rect.fromCircle(center: center, radius: center.distance + 1),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
      )
      ..close();
  }

  /// Everything on the left of the pendulum.
  static Path _besidePendulum(double time, Size size) {
    final angle = PendulumLayout.angleAt(time, size.aspectRatio);
    final reach = size.longestSide * 3;
    final pivot = Offset(
      size.width / 2,
      -size.height * PendulumLayout.pivotAbove,
    );
    final along = Offset(math.sin(angle), math.cos(angle)) * reach;
    final left = Offset(-math.cos(angle), math.sin(angle)) * reach;
    return Path()..addPolygon([
      pivot - along,
      pivot + along,
      pivot + along + left,
      pivot - along + left,
    ], true);
  }
}
