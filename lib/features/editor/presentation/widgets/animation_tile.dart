import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../domain/entities/photo_animation.dart';
import '../../domain/entities/slide.dart';
import '../../domain/entities/slideshow.dart';
import '../../domain/entities/slideshow_timeline.dart';
import '../l10n/animation_text.dart';
import 'photo_image.dart';
import 'picture_tile.dart';
import 'slideshow_view.dart';

/// Plays one animation again and again between two photos.
class AnimationTile extends StatelessWidget {
  const AnimationTile({
    super.key,
    required this.animation,
    required this.photos,
    required this.loop,
    required this.isSelected,
    required this.onTap,
  });

  /// How long [loop] takes. The change plays in the middle of it, as fast as
  /// in the video.
  static const Duration loopLength = Duration(milliseconds: 3000);

  final PhotoAnimation animation;

  /// Two photos, or none when there are no photos.
  final List<Slide> photos;
  final Animation<double> loop;
  final bool isSelected;
  final VoidCallback onTap;

  /// Where the change is when [loop] has the value [t].
  Duration _positionAt(double t) {
    final since = loopLength * t - (loopLength - animation.change) * 0.5;
    final within = since < Duration.zero
        ? Duration.zero
        : since > animation.change
        ? animation.change
        : since;
    return SlideshowTimeline.slot + within;
  }

  @override
  Widget build(BuildContext context) {
    final slideshow = Slideshow([
      for (final photo in photos)
        Slide(path: photo.path, look: photo.look, animation: animation),
    ]);
    return PictureTile(
      label: animation.label(context.l10n),
      isSelected: isSelected,
      onTap: onTap,
      child: photos.isEmpty
          ? ColoredBox(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
            )
          : AnimatedBuilder(
              animation: loop,
              builder: (context, _) => SlideshowView(
                slideshow: slideshow,
                moment: slideshow.timeline.at(_positionAt(loop.value)),
                decodeHeight: PhotoImage.tileHeight,
              ),
            ),
    );
  }
}
