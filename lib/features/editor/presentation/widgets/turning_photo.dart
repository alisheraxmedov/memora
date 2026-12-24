import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../domain/entities/photo_animation.dart';

/// One side of a change in which the photo turns: like a page, on the side of
/// a cube, or flat around its middle.
class TurningPhoto extends StatelessWidget {
  const TurningPhoto({
    super.key,
    required this.animation,
    required this.progress,
    required this.isIncoming,
    required this.child,
  });

  final PhotoAnimation animation;
  final double progress;
  final bool isIncoming;
  final Widget child;

  /// How far the side is turned, from -1 to 1. The new photo ends at 0.
  double get _turn => isIncoming ? progress - 1 : progress;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Transform(
      alignment: Alignment.center,
      transform: _matrix(constraints.biggest),
      child: child,
    ),
  );

  Matrix4 _matrix(Size size) {
    // The encoder looks from twice the width away.
    final eye = Matrix4.identity()..setEntry(3, 2, 1 / (2 * size.width));
    switch (animation) {
      case PhotoAnimation.cube:
        final half = size.width / 2;
        return eye
          ..translateByDouble(0, 0, half, 1)
          ..rotateY(_turn * math.pi / 2)
          ..translateByDouble(0, 0, -half, 1);
      case PhotoAnimation.spin:
        final angle = _turn * math.pi;
        final cover = _coverScale(size, angle);
        return Matrix4.rotationZ(angle)..scaleByDouble(cover, cover, 1, 1);
      default:
        return eye..rotateY(_turn * math.pi);
    }
  }

  /// How much a turned photo has to grow to leave no empty corner.
  static double _coverScale(Size size, double angle) {
    final (w, h) = (size.width, size.height);
    final (c, s) = (math.cos(angle).abs(), math.sin(angle).abs());
    return math.max((w * c + h * s) / w, (w * s + h * c) / h);
  }
}
