import '../../domain/entities/saved_video.dart';

class VideosState {
  const VideosState(this.videos);

  static const int _bytesInMegabyte = 1000 * 1000;

  /// The newest first.
  final List<SavedVideo> videos;

  bool get isEmpty => videos.isEmpty;

  /// How much room all videos take, at least 1 when there are any.
  int get megabytes =>
      (videos.fold(0, (sum, video) => sum + video.bytes) / _bytesInMegabyte)
          .ceil();
}
