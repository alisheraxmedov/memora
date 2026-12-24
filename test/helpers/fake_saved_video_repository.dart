import 'package:memora/core/errors/result.dart';
import 'package:memora/features/videos/domain/entities/saved_video.dart';
import 'package:memora/features/videos/domain/repositories/saved_video_repository.dart';

/// Keeps the videos in a list.
class FakeSavedVideoRepository implements SavedVideoRepository {
  List<SavedVideo> videos = [];
  final List<String> shared = [];

  /// When set, reading and deleting fail with it.
  Result<Never>? failure;

  @override
  Future<Result<List<SavedVideo>>> all() async =>
      failure ?? Result.ok([...videos]);

  @override
  Future<Result<void>> delete(SavedVideo video) async {
    if (failure case final failure?) return failure;
    videos.remove(video);
    return const Result.ok(null);
  }

  @override
  Future<Result<void>> share(SavedVideo video) async {
    shared.add(video.path);
    return const Result.ok(null);
  }
}

/// A video of nine seconds made on [day] December.
SavedVideo savedVideo(int day) => SavedVideo(
  path: '/videos/$day.mp4',
  thumbnailPath: '/videos/$day.png',
  createdAt: DateTime(2026, 12, day, 10, 5),
  length: const Duration(seconds: 9),
  bytes: 4200000,
);
