import '../../../../core/errors/result.dart';
import '../entities/music_track.dart';

/// The sound under the preview. One track plays at a time, in a loop.
abstract interface class MusicPlaybackRepository {
  /// Answers how long the track is, or null when that is not known.
  Future<Result<Duration?>> play(MusicTrack track);

  Future<void> pause();

  /// Moves to where the looping track is at [position] of the video.
  Future<void> seek(Duration position);
}
