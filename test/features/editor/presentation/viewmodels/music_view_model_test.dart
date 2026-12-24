import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memora/core/errors/app_failure.dart';
import 'package:memora/core/errors/result.dart';
import 'package:memora/features/editor/domain/entities/music_track.dart';
import 'package:memora/features/editor/presentation/viewmodels/music_state.dart';
import 'package:memora/features/editor/presentation/viewmodels/music_view_model.dart';
import 'package:memora/features/editor/presentation/viewmodels/notice_view_model.dart';
import 'package:memora/features/editor/presentation/viewmodels/playback_view_model.dart';

import '../../../../helpers/editor_fakes.dart';
import '../../../../helpers/fake_online_music_repository.dart';

void main() {
  group('MusicViewModel', () {
    const song = MusicTrack.fromPhone(name: 'Qoʻshiq', path: '/song.mp3');
    late EditorFakes fakes;
    late ProviderContainer container;
    late MusicViewModel viewModel;

    MusicState state() => container.read(musicViewModelProvider);
    bool isPlaying() => container.read(playbackViewModelProvider).isPlaying;

    setUp(() {
      fakes = EditorFakes();
      container = fakes.container();
      viewModel = container.read(musicViewModelProvider.notifier);
    });

    test('should play from the start when a new track is chosen', () {
      // Act
      viewModel.select(FakeOnlineMusicRepository.festive);

      // Assert
      expect(state().track, FakeOnlineMusicRepository.festive);
      expect(isPlaying(), isTrue);
      expect(
        container.read(playbackViewModelProvider).musicSeek?.position,
        Duration.zero,
      );
    });

    test('should pause when the chosen track is tapped again', () {
      // Act
      viewModel
        ..select(FakeOnlineMusicRepository.festive)
        ..select(FakeOnlineMusicRepository.festive);

      // Assert
      expect(isPlaying(), isFalse);
    });

    test(
      'should choose and list a track when it comes from the phone',
      () async {
        fakes.music.picked = const Result.ok(song);

        await viewModel.pickFromPhone();

        expect(state().track, song);
        expect(state().phoneTrack, song);
      },
    );

    test('should keep the track when the picker is closed', () async {
      await viewModel.pickFromPhone();

      expect(state().track, MusicTrack.silent);
    });

    test('should drop a phone track when it cannot be played', () async {
      // Arrange
      fakes.music.picked = const Result.ok(song);
      await viewModel.pickFromPhone();

      // Act
      viewModel.onUnplayable(song, const AudioUnreadableFailure());

      // Assert
      expect(state().track, MusicTrack.silent);
      expect(state().phoneTrack, isNull);
      expect(
        container.read(noticeViewModelProvider),
        const AudioUnreadableFailure(),
      );
    });

    test('should ignore a failure when another track is chosen by then', () {
      // Act
      viewModel.onUnplayable(song, const AudioUnreadableFailure());

      // Assert
      expect(state().track, MusicTrack.silent);
      expect(container.read(noticeViewModelProvider), isNull);
    });
  });
}
