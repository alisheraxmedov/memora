import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../domain/entities/photo_overlay.dart';
import '../../drawing/overlay_text.dart';

/// Where a text or an icon is on the screen: the turned box around it, whose
/// corners hold the handles.
class OverlayFrame {
  OverlayFrame(PhotoOverlay overlay, Rect photo)
    : center =
          photo.topLeft +
          Offset(overlay.x * photo.width, overlay.y * photo.height),
      rotation = overlay.rotation,
      size = _roomy(overlay.sizeOn(photo.width));

  static const double _margin = 10;

  /// A smaller box would leave no place between the handles for a finger.
  static const Size _smallest = Size(84, 60);

  final Offset center;
  final double rotation;
  final Size size;

  Offset get topLeft => _corner(-1, -1);
  Offset get topRight => _corner(1, -1);
  Offset get bottomRight => _corner(1, 1);

  bool contains(Offset point) {
    final local = _turned(point - center, -rotation);
    return local.dx.abs() <= size.width / 2 &&
        local.dy.abs() <= size.height / 2;
  }

  Offset _corner(int x, int y) =>
      center +
      _turned(Offset(x * size.width / 2, y * size.height / 2), rotation);

  static Offset _turned(Offset offset, double angle) => Offset(
    offset.dx * math.cos(angle) - offset.dy * math.sin(angle),
    offset.dx * math.sin(angle) + offset.dy * math.cos(angle),
  );

  static Size _roomy(Size content) => Size(
    math.max(content.width + 2 * _margin, _smallest.width),
    math.max(content.height + 2 * _margin, _smallest.height),
  );
}
