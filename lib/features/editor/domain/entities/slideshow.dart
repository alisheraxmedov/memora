import 'photo_animation.dart';
import 'shot.dart';
import 'slide.dart';
import 'slideshow_timeline.dart';

/// The photos of a video in order. It says what the preview and the export
/// have to draw when every photo has its own animation.
class Slideshow {
  Slideshow(this.slides);

  final List<Slide> slides;

  late final List<Shot> shots = _findShots();

  int get length => slides.length;

  bool get isEmpty => slides.isEmpty;

  late final SlideshowTimeline timeline = SlideshowTimeline([
    for (var i = 0; i < length; i++) animationOf(i).change,
  ]);

  /// The first photo replaces nothing, so it looks like the change after it.
  PhotoAnimation animationOf(int index) =>
      slides[index == 0 && length > 1 ? 1 : index].animation;

  bool isPolaroid(int index) => animationOf(index) == PhotoAnimation.polaroid;

  /// Whether some photo comes in with [animation].
  bool has(PhotoAnimation animation) => changesWith(animation).isNotEmpty;

  /// The photos that come in with [animation]. The first one is there from the
  /// start.
  List<int> changesWith(PhotoAnimation animation) => [
    for (var i = 1; i < length; i++)
      if (animationOf(i) == animation) i,
  ];

  Shot shotOf(int index) => shots.firstWhere((shot) => shot.last >= index);

  /// The animation of the whole video, or null when it has several.
  PhotoAnimation? get commonAnimation {
    if (isEmpty) return null;
    final first = animationOf(0);
    for (var i = 1; i < length; i++) {
      if (animationOf(i) != first) return null;
    }
    return first;
  }

  List<Shot> _findShots() {
    final shots = <Shot>[];
    var first = 0;
    for (var i = 1; i <= length; i++) {
      final joins = i < length && isPolaroid(i) && isPolaroid(i - 1);
      if (joins) continue;
      shots.add(Shot(first, i - 1));
      first = i;
    }
    return shots;
  }
}
