import 'package:material_ui/material_ui.dart';

import '../../domain/entities/photo_animation.dart';
import '../../domain/entities/polaroid_layout.dart';
import '../../domain/entities/slideshow.dart';
import '../../domain/entities/slideshow_moment.dart';
import 'change_overlay.dart';
import 'shot_view.dart';
import 'slideshow_layer.dart';

/// One moment of the slideshow, drawn like the finished video.
class SlideshowView extends StatelessWidget {
  const SlideshowView({
    super.key,
    required this.slideshow,
    required this.moment,
    required this.decodeHeight,
  });

  final Slideshow slideshow;
  final SlideshowMoment moment;
  final int decodeHeight;

  @override
  Widget build(BuildContext context) {
    final index = moment.index;
    final animation = slideshow.animationOf(index);
    // A card that falls on a pile belongs to the same shot as that pile.
    final isShotChanging =
        moment.isTransition && slideshow.shotOf(index).first == index;
    return ColoredBox(
      color: switch (animation) {
        // Behind a turning photo the encoder draws black too.
        PhotoAnimation.flip ||
        PhotoAnimation.cube when moment.isTransition => Colors.black,
        _ => const Color(PolaroidLayout.tableColor),
      },
      child: ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: [
            for (final i in [if (isShotChanging) index - 1, index])
              SlideshowLayer(
                key: ValueKey(slideshow.shotOf(i).first),
                animation: animation,
                moment: moment,
                isIncoming: i == index,
                child: ShotView(
                  slideshow: slideshow,
                  index: i,
                  moment: moment,
                  decodeHeight: decodeHeight,
                ),
              ),
            if (moment.isTransition && ChangeOverlay.isNeeded(animation))
              ChangeOverlay(animation: animation, moment: moment),
          ],
        ),
      ),
    );
  }
}
