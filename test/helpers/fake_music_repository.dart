import 'package:memora/core/errors/result.dart';
import 'package:memora/features/editor/domain/entities/music_track.dart';
import 'package:memora/features/editor/domain/repositories/music_repository.dart';

class FakeMusicRepository implements MusicRepository {
  Result<MusicTrack?> picked = const Result.ok(null);

  @override
  Future<Result<MusicTrack?>> pickFromPhone() async => picked;
}
