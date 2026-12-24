import 'package:material_ui/material_ui.dart';

import '../../domain/entities/photo_animation.dart';
import '../../domain/entities/slideshow.dart';
import '../../domain/entities/slideshow_moment.dart';
import '../../domain/entities/slideshow_timeline.dart';
import 'polaroid_pile.dart';
import 'slide_picture.dart';

/// Photo [index] filling the frame, or the pile of cards it lies on.
class ShotView extends StatelessWidget {
  const ShotView({
    super.key,
    required this.slideshow,
    required this.index,
    required this.moment,
    required this.decodeHeight,
  });

  final Slideshow slideshow;
  final int index;
  final SlideshowMoment moment;
  final int decodeHeight;

  Duration get _sinceStart =>
      moment.sinceStart + SlideshowTimeline.slot * (moment.index - index);

  @override
  Widget build(BuildContext context) {
    final animation = slideshow.animationOf(index);
    if (animation == PhotoAnimation.polaroid) {
      return PolaroidPile(
        slideshow: slideshow,
        first: slideshow.shotOf(index).first,
        last: index,
        fall: index == moment.index ? moment.progress : 1,
        decodeHeight: decodeHeight,
      );
    }
    final picture = SlidePicture(
      slide: slideshow.slides[index],
      decodeHeight: decodeHeight,
    );
    if (animation != PhotoAnimation.zoom) return picture;
    return ClipRect(
      child: Transform.scale(
        scale: SlideshowTimeline.zoomAt(_sinceStart),
        child: picture,
      ),
    );
  }
}
