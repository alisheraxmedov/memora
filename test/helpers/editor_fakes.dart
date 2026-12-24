import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:memora/core/errors/result.dart';
import 'package:memora/features/connection/connection_providers.dart';
import 'package:memora/features/editor/editor_providers.dart';
import 'package:memora/features/editor/presentation/viewmodels/editor_view_model.dart';
import 'package:memora/features/editor/presentation/viewmodels/photos_view_model.dart';

import 'package:memora/features/profile/domain/entities/app_language.dart';
import 'package:memora/features/profile/profile_providers.dart';
import 'package:memora/features/videos/videos_providers.dart';

import 'fake_connection_repository.dart';
import 'fake_music_playback_repository.dart';
import 'fake_music_repository.dart';
import 'fake_online_music_repository.dart';
import 'fake_photo_repository.dart';
import 'fake_saved_video_repository.dart';
import 'fake_settings_repository.dart';
import 'fake_video_repository.dart';

/// The phone of a test: every repository of the app, replaced by a fake. The
/// app speaks Uzbek unless the test sets another language.
class EditorFakes {
  final connection = FakeConnectionRepository();
  final photos = FakePhotoRepository();
  final music = FakeMusicRepository();
  final onlineMusic = FakeOnlineMusicRepository();
  final playback = FakeMusicPlaybackRepository();
  final video = FakeVideoRepository();
  final savedVideos = FakeSavedVideoRepository();
  final settings = FakeSettingsRepository()..language = AppLanguage.uzbek;

  List<Override> get overrides => [
    connectionRepositoryProvider.overrideWithValue(connection),
    photoRepositoryProvider.overrideWithValue(photos),
    musicRepositoryProvider.overrideWithValue(music),
    onlineMusicRepositoryProvider.overrideWithValue(onlineMusic),
    musicPlaybackRepositoryProvider.overrideWithValue(playback),
    videoRepositoryProvider.overrideWithValue(video),
    savedVideoRepositoryProvider.overrideWithValue(savedVideos),
    settingsRepositoryProvider.overrideWithValue(settings),
    savedLanguageProvider.overrideWithValue(settings.language),
  ];

  /// A container for view model tests, with the editor alive as on its page.
  ProviderContainer container() =>
      ProviderContainer.test(overrides: overrides)
        ..listen(editorViewModelProvider, (_, _) {});

  /// Picks [count] photos named p0, p1 and so on.
  Future<void> pickPhotos(ProviderContainer container, int count) {
    photos.picked = Result.ok([for (var i = 0; i < count; i++) 'p$i']);
    return container.read(photosViewModelProvider.notifier).pick();
  }
}
