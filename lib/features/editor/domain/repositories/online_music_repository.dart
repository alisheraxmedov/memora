import '../../../../core/errors/result.dart';
import '../entities/music_track.dart';

/// Music that is on the internet.
abstract interface class OnlineMusicRepository {
  /// Every track there is. Empty when the app has no source of music yet.
  Future<Result<List<MusicTrack>>> tracks();
}
