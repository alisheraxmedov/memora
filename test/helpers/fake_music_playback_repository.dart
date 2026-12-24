import 'package:memora/core/errors/app_failure.dart';
import 'package:memora/core/errors/result.dart';
import 'package:memora/features/editor/domain/entities/music_source.dart';
import 'package:memora/features/editor/domain/entities/music_track.dart';
import 'package:memora/features/editor/domain/repositories/music_playback_repository.dart';

/// Remembers what is heard instead of making a sound.
class FakeMusicPlaybackRepository implements MusicPlaybackRepository {
  /// Paths of tracks that cannot be played.
  final Set<String> unplayable = {};
  final List<Duration> seeks = [];
  MusicTrack? playing;

  /// How long every track is.
  Duration? length;

  @override
  Future<Result<Duration?>> play(MusicTrack track) async {
    if (unplayable.contains(track.path)) {
      return Result.error(
        track.source == MusicSource.internet
            ? const NoInternetFailure()
            : const AudioUnreadableFailure(),
      );
    }
    playing = track;
    return Result.ok(length);
  }

  @override
  Future<void> pause() async => playing = null;

  @override
  Future<void> seek(Duration position) async => seeks.add(position);
}
