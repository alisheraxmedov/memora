import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:just_audio/just_audio.dart';
import 'package:pro_video_editor/pro_video_editor.dart';

import '../../core/constants/music_host.dart';
import '../../core/services/service_providers.dart';
import 'data/repositories/music_playback_repository_impl.dart';
import 'data/repositories/music_repository_impl.dart';
import 'data/repositories/online_music_repository_impl.dart';
import 'data/repositories/photo_repository_impl.dart';
import 'data/repositories/video_repository_impl.dart';
import 'data/services/audio_picker_service.dart';
import 'data/services/audio_player_service.dart';
import 'data/services/frame_composer.dart';
import 'data/services/gallery_service.dart';
import 'data/services/music_catalog_service.dart';
import 'data/services/photo_picker_service.dart';
import 'data/services/picture_service.dart';
import 'data/services/video_encoder_service.dart';
import 'domain/repositories/music_playback_repository.dart';
import 'domain/repositories/music_repository.dart';
import 'domain/repositories/online_music_repository.dart';
import 'domain/repositories/photo_repository.dart';
import 'domain/repositories/video_repository.dart';

// The one place where the repositories get their implementations. View models
// know the interfaces only, and tests override these providers.

final photoPickerServiceProvider = Provider(
  (ref) => PhotoPickerService(ImagePicker()),
);

final audioPlayerServiceProvider = Provider((ref) {
  final player = AudioPlayerService(AudioPlayer());
  ref.onDispose(player.dispose);
  return player;
});

final videoEncoderServiceProvider = Provider(
  (ref) => VideoEncoderService(ProVideoEditor.instance),
);

final photoRepositoryProvider = Provider<PhotoRepository>(
  (ref) => PhotoRepositoryImpl(ref.watch(photoPickerServiceProvider)),
);

final musicRepositoryProvider = Provider<MusicRepository>(
  (ref) => const MusicRepositoryImpl(AudioPickerService()),
);

final onlineMusicRepositoryProvider = Provider<OnlineMusicRepository>(
  (ref) => OnlineMusicRepositoryImpl(
    MusicCatalogService(ref.watch(webClientProvider), musicHost),
  ),
);

final musicPlaybackRepositoryProvider = Provider<MusicPlaybackRepository>(
  (ref) => MusicPlaybackRepositoryImpl(ref.watch(audioPlayerServiceProvider)),
);

final videoRepositoryProvider = Provider<VideoRepository>((ref) {
  const composer = FrameComposer(Size(1080, 1920));
  return VideoRepositoryImpl(
    composer: composer,
    pictures: const PictureService(composer),
    encoder: ref.watch(videoEncoderServiceProvider),
    gallery: const GalleryService(),
    share: ref.watch(shareServiceProvider),
    store: ref.watch(videoStoreProvider),
    web: ref.watch(webClientProvider),
  );
});
