import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memora/core/errors/app_failure.dart';
import 'package:memora/features/connection/presentation/viewmodels/connection_view_model.dart';
import 'package:memora/features/editor/domain/entities/music_track.dart';
import 'package:memora/features/editor/presentation/viewmodels/editor_view_model.dart';
import 'package:memora/features/editor/presentation/viewmodels/music_view_model.dart';
import 'package:memora/features/editor/presentation/viewmodels/notice_view_model.dart';
import 'package:memora/features/editor/presentation/viewmodels/playback_view_model.dart';
import 'package:memora/features/editor/presentation/viewmodels/preview_music_controller.dart';

import '../../../../helpers/editor_fakes.dart';
import '../../../../helpers/fake_online_music_repository.dart';

void main() {
  group('PreviewMusicController', () {
    late EditorFakes fakes;
    late ProviderContainer container;

    setUp(() async {
      fakes = EditorFakes();
      container = fakes.container()
        ..listen(previewMusicControllerProvider, (_, _) {});
      container
          .read(musicViewModelProvider.notifier)
          .select(FakeOnlineMusicRepository.festive);
      await fakes.pickPhotos(container, 2);
      await container.pump();
    });

    test('should play the chosen track when the preview runs', () {
      expect(fakes.playback.playing, FakeOnlineMusicRepository.festive);
    });

    test('should be silent when the preview is paused', () async {
      // Act
      container.read(playbackViewModelProvider.notifier).toggle();
      await container.pump();

      // Assert
      expect(fakes.playback.playing, isNull);
    });

    test('should be silent when a video without music is chosen', () async {
      // Act
      container.read(musicViewModelProvider.notifier).select(MusicTrack.silent);
      await container.pump();

      // Assert
      expect(fakes.playback.playing, isNull);
    });

    test('should be silent when a video is being made', () async {
      // Act
      container.read(editorViewModelProvider.notifier).showExporting();
      await container.pump();

      // Assert
      expect(fakes.playback.playing, isNull);
    });

    test('should start the music again when the preview loops', () async {
      // Arrange
      fakes.playback.seeks.clear();

      // Act
      container.read(playbackViewModelProvider.notifier).onPreviewLooped();
      await container.pump();

      // Assert
      expect(fakes.playback.seeks, [Duration.zero]);
    });

    test('should choose silence when an online track cannot play', () async {
      // Arrange
      fakes.playback.unplayable.add(FakeOnlineMusicRepository.calm.path);

      // Act
      container
          .read(musicViewModelProvider.notifier)
          .select(FakeOnlineMusicRepository.calm);
      await container.pump();
      await container.pump();
      await container.pump();

      // Assert
      expect(container.read(musicViewModelProvider).track, MusicTrack.silent);
      expect(
        container.read(noticeViewModelProvider),
        isA<AudioUnreadableFailure>(),
      );
    });

    test(
      'should keep the choice and play it when the internet is back',
      () async {
        // Arrange
        container.read(connectionViewModelProvider.notifier).resume();
        fakes.connection.internet = false;
        fakes.playback.unplayable.add(FakeOnlineMusicRepository.calm.path);
        container
            .read(musicViewModelProvider.notifier)
            .select(FakeOnlineMusicRepository.calm);
        await container.pump();
        await container.pump();
        final kept = container.read(musicViewModelProvider).track;
        final notice = container.read(noticeViewModelProvider);

        // Act
        fakes.playback.unplayable.clear();
        fakes.connection.internet = true;
        await container.pump();
        await container.pump();

        // Assert
        expect(kept, FakeOnlineMusicRepository.calm);
        expect(notice, isNull);
        expect(fakes.playback.playing, FakeOnlineMusicRepository.calm);
      },
    );
  });
}
