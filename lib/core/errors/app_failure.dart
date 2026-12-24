/// Why something the person asked for did not work.
sealed class AppFailure implements Exception {
  const AppFailure();
}

final class StorageFullFailure extends AppFailure {
  const StorageFullFailure();
}

final class GalleryPermissionFailure extends AppFailure {
  const GalleryPermissionFailure();
}

final class PhotosUnavailableFailure extends AppFailure {
  const PhotosUnavailableFailure();
}

final class TooManyPhotosFailure extends AppFailure {
  const TooManyPhotosFailure(this.limit);

  /// How many photos one video can have.
  final int limit;
}

final class AudioUnreadableFailure extends AppFailure {
  const AudioUnreadableFailure();
}

final class NoInternetFailure extends AppFailure {
  const NoInternetFailure();
}

final class UnexpectedFailure extends AppFailure {
  const UnexpectedFailure();
}

/// The person stopped the export themselves; nothing to show.
final class CanceledFailure extends AppFailure {
  const CanceledFailure();
}
