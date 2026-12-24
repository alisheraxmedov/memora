import '../../../../core/errors/result.dart';
import '../entities/saved_video.dart';

abstract interface class SavedVideoRepository {
  /// The videos made in this app, the newest first.
  Future<Result<List<SavedVideo>>> all();

  Future<Result<void>> delete(SavedVideo video);

  Future<Result<void>> share(SavedVideo video);
}
