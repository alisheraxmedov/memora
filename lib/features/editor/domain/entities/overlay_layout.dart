/// The size of texts and icons, as fractions of the width of the photo. Shared
/// by the preview and the export so that both draw the same thing.
abstract final class OverlayLayout {
  static const double textSize = 0.09;
  static const double iconSize = 0.2;

  /// A longer text goes on in the next line.
  static const double maxWidth = 0.9;
}
