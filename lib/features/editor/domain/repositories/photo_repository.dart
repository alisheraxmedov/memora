import '../../../../core/errors/result.dart';

/// Photos from the phone.
abstract interface class PhotoRepository {
  /// Paths of the photos the person chose, empty when they chose none.
  /// Some phones let more than [limit] through.
  Future<Result<List<String>>> pickPhotos({required int limit});

  /// Photos chosen just before the phone closed the app to free memory.
  Future<Result<List<String>>> recoverLostPhotos();
}
