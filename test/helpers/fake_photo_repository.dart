import 'package:memora/core/errors/result.dart';
import 'package:memora/features/editor/domain/repositories/photo_repository.dart';

/// Answers a pick with [picked] and remembers the limit it was given.
class FakePhotoRepository implements PhotoRepository {
  Result<List<String>> picked = const Result.ok([]);
  Result<List<String>> lost = const Result.ok([]);
  int? lastLimit;

  @override
  Future<Result<List<String>>> pickPhotos({required int limit}) async {
    lastLimit = limit;
    return picked;
  }

  @override
  Future<Result<List<String>>> recoverLostPhotos() async => lost;
}
