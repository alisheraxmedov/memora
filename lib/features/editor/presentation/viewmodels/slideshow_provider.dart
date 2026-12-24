import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/photo_position.dart';
import '../../domain/entities/player_caption.dart';
import '../../domain/entities/slide.dart';
import '../../domain/entities/slideshow.dart';
import '../../domain/entities/slideshow_timeline.dart';
import 'animation_view_model.dart';
import 'frame_view_model.dart';
import 'look_view_model.dart';
import 'music_view_model.dart';
import 'overlays_view_model.dart';
import 'photo_positions_view_model.dart';
import 'photos_view_model.dart';

/// Where in the time of a photo the music player frame stands.
const Duration _captionTime = Duration(seconds: 1);

/// The photos with everything chosen for them. The preview shows this and the
/// video is made from it.
final slideshowProvider = Provider<Slideshow>((ref) {
  final photos = ref.watch(photosViewModelProvider.select((it) => it.photos));
  final animations = ref.watch(animationViewModelProvider);
  final positions = ref.watch(photoPositionsViewModelProvider);
  final looks = ref.watch(lookViewModelProvider);
  final frames = ref.watch(frameViewModelProvider);
  final track = ref.watch(musicViewModelProvider.select((it) => it.track));
  final overlays = ref.watch(
    overlaysViewModelProvider.select((it) => it.byPhoto),
  );
  return Slideshow([
    for (final (index, photo) in photos.indexed)
      Slide(
        path: photo.path,
        animation: animations.of(photo.id),
        position: positions[photo.id] ?? const PhotoPosition(),
        look: looks.of(photo.id),
        frame: frames.of(photo.id),
        caption: PlayerCaption(
          title: track.isSilent ? 'Memora' : track.name,
          artist: track.artist,
          position: SlideshowTimeline.slot * index + _captionTime,
          length: SlideshowTimeline.lengthOf(photos.length),
        ),
        overlays: overlays[photo.id] ?? const [],
      ),
  ]);
});
