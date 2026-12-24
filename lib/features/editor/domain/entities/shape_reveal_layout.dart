import 'photo_animation.dart';

/// How large the heart and the star that uncover a photo grow. Shared by the
/// preview and the export.
abstract final class ShapeRevealLayout {
  static const double _heart = 2.1;
  static const double _star = 2.9;

  /// The side of the box around the shape when it covers the whole frame, as
  /// a part of the frame's longer side.
  static double fullSide(PhotoAnimation animation) =>
      animation == PhotoAnimation.star ? _star : _heart;
}
