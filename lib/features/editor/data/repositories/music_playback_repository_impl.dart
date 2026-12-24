import '../../../../core/errors/app_failure.dart';
import '../../../../core/errors/result.dart';
import '../../domain/entities/music_source.dart';
import '../../domain/entities/music_track.dart';
import '../../domain/repositories/music_playback_repository.dart';
import '../services/audio_player_service.dart';

class MusicPlaybackRepositoryImpl implements MusicPlaybackRepository {
  const MusicPlaybackRepositoryImpl(this._player);

  final AudioPlayerService _player;

  @override
  Future<Result<Duration?>> play(MusicTrack track) async {
    try {
      return Result.ok(await _player.play(track));
    } on Exception {
      return Result.error(
        track.source == MusicSource.internet
            ? const NoInternetFailure()
            : const AudioUnreadableFailure(),
      );
    }
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(Duration position) async {
    try {
      await _player.seek(position);
    } on Exception {
      // play() reports a track that cannot be loaded.
    }
  }
}
