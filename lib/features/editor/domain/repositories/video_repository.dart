import '../../../../core/errors/result.dart';
import '../entities/video_project.dart';

/// Videos made on this phone.
abstract interface class VideoRepository {
  /// Makes the video and returns its path. [onProgress] gets 0 to 1.
  Future<Result<String>> create(
    VideoProject project, {
    required void Function(double progress) onProgress,
  });

  /// Stops [create], which then ends with a CanceledFailure.
  Future<void> cancel();

  Future<Result<void>> saveToGallery(String path);

  Future<Result<void>> share(String path);
}
