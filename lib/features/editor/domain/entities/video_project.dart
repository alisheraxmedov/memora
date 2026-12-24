import 'music_track.dart';
import 'slideshow.dart';

/// Everything a video is made from.
class VideoProject {
  const VideoProject({required this.slideshow, required this.track});

  static const int minPhotos = 2;
  static const int maxPhotos = 30;

  final Slideshow slideshow;
  final MusicTrack track;
}
