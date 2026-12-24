/// Which part of a photo is seen when it is larger than its place.
class PhotoPosition {
  const PhotoPosition({this.x = 0, this.y = 0});

  /// From -1, the left edge of the photo, to 1, the right one. 0 is the middle.
  final double x;

  /// From -1, the top of the photo, to 1, the bottom.
  final double y;

  /// The position after the photo is moved by [dx] and [dy]. The spare sizes
  /// are how much of the photo does not fit into its place.
  PhotoPosition moved(
    double dx,
    double dy, {
    required double spareWidth,
    required double spareHeight,
  }) => PhotoPosition(
    x: _moved(x, dx, spareWidth),
    y: _moved(y, dy, spareHeight),
  );

  static double _moved(double from, double by, double spare) =>
      // Less than a pixel is only a rounding error: there is nowhere to go.
      spare < 1 ? from : (from - 2 * by / spare).clamp(-1, 1).toDouble();

  @override
  bool operator ==(Object other) =>
      other is PhotoPosition && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);
}
