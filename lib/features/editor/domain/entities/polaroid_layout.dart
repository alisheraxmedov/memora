/// Where a Polaroid card sits, as fractions of the video frame. Shared by the
/// preview and the export so that both draw the same card.
abstract final class PolaroidLayout {
  /// The surface under the cards, as ARGB.
  static const int tableColor = 0xFF26282D;

  static const double left = 0.11;
  static const double top = 0.16;

  /// White border, as fractions of the card's width.
  static const double border = 0.064;
  static const double bottomBorder = 0.218;

  /// How far above its place a card starts, as a fraction of the card height.
  static const double drop = 1.5;

  static const double _tilt = 0.0873;
  static const double _spin = 0.2443;

  /// Cards lean left and right in turn, in radians.
  static double tilt(int index) => index.isEven ? -_tilt : _tilt;

  /// The lean of a card that has just started to fall.
  static double startTilt(int index) => tilt(index) + _spin;
}
