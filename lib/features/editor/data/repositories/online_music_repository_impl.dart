import '../../../../core/errors/app_failure.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/services/web_exception.dart';
import '../../domain/entities/music_track.dart';
import '../../domain/repositories/online_music_repository.dart';
import '../services/music_catalog_service.dart';

class OnlineMusicRepositoryImpl implements OnlineMusicRepository {
  const OnlineMusicRepositoryImpl(this._catalog);

  final MusicCatalogService _catalog;

  @override
  Future<Result<List<MusicTrack>>> tracks() async {
    try {
      return Result.ok(await _catalog.tracks());
    } on WebException {
      return const Result.error(NoInternetFailure());
    } on FormatException {
      return const Result.error(UnexpectedFailure());
    }
  }
}
