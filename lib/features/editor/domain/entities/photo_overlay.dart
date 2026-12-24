import 'overlay_font.dart';
import 'overlay_layout.dart';

/// A text or an icon on top of a photo.
class PhotoOverlay {
  const PhotoOverlay.text({
    required this.id,
    required this.content,
    this.font = OverlayFont.plain,
    this.color = white,
    this.x = 0.5,
    this.y = 0.5,
    this.scale = 1,
    this.rotation = 0,
  }) : isIcon = false;

  /// An icon is an emoji. It has its own colours.
  const PhotoOverlay.icon({
    required this.id,
    required this.content,
    this.x = 0.5,
    this.y = 0.5,
    this.scale = 1,
    this.rotation = 0,
  }) : isIcon = true,
       font = OverlayFont.plain,
       color = white;

  const PhotoOverlay._({
    required this.id,
    required this.isIcon,
    required this.content,
    required this.font,
    required this.color,
    required this.x,
    required this.y,
    required this.scale,
    required this.rotation,
  });

  static const int white = 0xFFFFFFFF;

  static const double minScale = 0.4;
  static const double maxScale = 5;

  final int id;
  final bool isIcon;
  final String content;
  final OverlayFont font;

  /// The colour of a text, as ARGB.
  final int color;

  /// The centre, as fractions of the width and the height of the photo.
  final double x;
  final double y;
  final double scale;

  /// In radians, clockwise.
  final double rotation;

  /// The size of its letters, as a fraction of the width of the photo.
  double get sizeRatio =>
      isIcon ? OverlayLayout.iconSize : OverlayLayout.textSize;

  /// Null for an icon, which is drawn with the emoji of the phone.
  String? get family => isIcon ? null : font.family;

  int get weight => isIcon ? 400 : font.weight;

  PhotoOverlay restyled({String? content, OverlayFont? font, int? color}) =>
      PhotoOverlay._(
        id: id,
        isIcon: isIcon,
        content: content ?? this.content,
        font: font ?? this.font,
        color: color ?? this.color,
        x: x,
        y: y,
        scale: scale,
        rotation: rotation,
      );

  /// Moved by a part of the photo, made larger and turned. The centre never
  /// leaves the photo, so it can always be caught again.
  PhotoOverlay transformed({
    double dx = 0,
    double dy = 0,
    double scaleBy = 1,
    double rotateBy = 0,
  }) => PhotoOverlay._(
    id: id,
    isIcon: isIcon,
    content: content,
    font: font,
    color: color,
    x: (x + dx).clamp(0, 1),
    y: (y + dy).clamp(0, 1),
    scale: (scale * scaleBy).clamp(minScale, maxScale),
    rotation: rotation + rotateBy,
  );
}
