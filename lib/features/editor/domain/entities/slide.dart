import 'photo_animation.dart';
import 'photo_frame.dart';
import 'photo_look.dart';
import 'photo_overlay.dart';
import 'photo_position.dart';
import 'player_caption.dart';

/// One photo of the video with everything that was chosen for it.
class Slide {
  const Slide({
    required this.path,
    this.animation = PhotoAnimation.dissolve,
    this.position = const PhotoPosition(),
    this.look = const PhotoLook(),
    this.frame = PhotoFrame.none,
    this.caption = const PlayerCaption(),
    this.overlays = const [],
  });

  final String path;

  /// How this photo replaces the one before it.
  final PhotoAnimation animation;

  /// Which part of the photo is seen.
  final PhotoPosition position;
  final PhotoLook look;
  final PhotoFrame frame;

  /// Used by the music player frame only.
  final PlayerCaption caption;
  final List<PhotoOverlay> overlays;
}
