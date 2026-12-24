import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../domain/entities/photo_overlay.dart';

/// A hold on a text or an icon: with one finger, with two, or by its corner.
/// It tells where the text goes as the fingers move.
class OverlayGrip {
  OverlayGrip.finger(this._start, Offset finger, this._photo)
    : _center = finger,
      _span = null;

  /// Two fingers move it, resize it and turn it.
  OverlayGrip.pinch(this._start, Offset first, Offset second, this._photo)
    : _center = (first + second) / 2,
      _span = second - first;

  /// The corner resizes and turns it around its own centre, [anchor].
  OverlayGrip.corner(this._start, Offset anchor, Offset finger, this._photo)
    : _center = anchor,
      _span = finger - anchor;

  /// Within this angle a text snaps to a straight line.
  static const double _snap = 0.06;
  static const double _quarter = math.pi / 2;

  final PhotoOverlay _start;
  final Size _photo;
  final Offset _center;
  final Offset? _span;

  /// The [center] of the fingers, and the [span] between them.
  PhotoOverlay moveTo(Offset center, [Offset? span]) {
    final moved = center - _center;
    final before = _span;
    final canTurn = before != null && span != null && before.distance > 0;
    return _start.transformed(
      dx: moved.dx / _photo.width,
      dy: moved.dy / _photo.height,
      scaleBy: canTurn ? span.distance / before.distance : 1,
      rotateBy: canTurn ? _straighten(span.direction - before.direction) : 0,
    );
  }

  double _straighten(double turn) {
    final rotation = _start.rotation + turn;
    final straight = (rotation / _quarter).roundToDouble() * _quarter;
    return (rotation - straight).abs() < _snap
        ? straight - _start.rotation
        : turn;
  }
}
