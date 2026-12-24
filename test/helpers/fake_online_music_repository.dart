import 'package:memora/core/errors/result.dart';
import 'package:memora/features/editor/domain/entities/music_track.dart';
import 'package:memora/features/editor/domain/repositories/online_music_repository.dart';

class FakeOnlineMusicRepository implements OnlineMusicRepository {
  static const calm = MusicTrack.fromInternet(
    name: 'Sokin oqshom',
    artist: 'Memora',
    url: 'https://music.test/calm.mp3',
  );
  static const festive = MusicTrack.fromInternet(
    name: 'Bayram',
    url: 'https://music.test/festive.mp3',
  );

  Result<List<MusicTrack>> answer = const Result.ok([calm, festive]);

  @override
  Future<Result<List<MusicTrack>>> tracks() async => answer;
}
