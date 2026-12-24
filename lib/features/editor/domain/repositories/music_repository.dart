import '../../../../core/errors/result.dart';
import '../entities/music_track.dart';

/// Music that is on the phone.
abstract interface class MusicRepository {
  /// A track from the phone, or null when the person chose none.
  Future<Result<MusicTrack?>> pickFromPhone();
}
