import 'package:material_ui/material_ui.dart';

import '../../domain/entities/photo_animation.dart';
import '../../domain/entities/slideshow_moment.dart';
import 'blurred_photo.dart';
import 'glitch_photo.dart';
import 'reveal_clipper.dart';
import 'turning_photo.dart';

/// Puts one side of a change where [animation] has it.
class SlideshowLayer extends StatelessWidget {
  const SlideshowLayer({
    super.key,
    required this.animation,
    required this.moment,
    required this.isIncoming,
    required this.child,
  });

  final PhotoAnimation animation;
  final SlideshowMoment moment;

  /// Whether [child] is the new picture or the one it replaces.
  final bool isIncoming;
  final Widget child;

  double get _progress => moment.progress;

  @override
  Widget build(BuildContext context) {
    if (!moment.isTransition) return child;
    final turning = TurningPhoto(
      animation: animation,
      progress: _progress,
      isIncoming: isIncoming,
      child: child,
    );
    final pushed = FractionalTranslation(
      translation: Offset(isIncoming ? 1 - _progress : -_progress, 0),
      child: child,
    );
    return switch (animation) {
      PhotoAnimation.dissolve || PhotoAnimation.zoom => _appearing(0, 1, child),
      PhotoAnimation.blur => _appearing(
        0.3,
        0.7,
        BlurredPhoto(progress: _progress, child: child),
      ),
      PhotoAnimation.light => _appearing(0.35, 0.65, child),
      PhotoAnimation.push => pushed,
      PhotoAnimation.whip => BlurredPhoto(
        progress: _progress,
        isSideways: true,
        child: pushed,
      ),
      PhotoAnimation.circle ||
      PhotoAnimation.heart ||
      PhotoAnimation.star ||
      PhotoAnimation.clock ||
      PhotoAnimation.pendulum =>
        isIncoming
            ? ClipPath(clipper: RevealClipper(animation, moment), child: child)
            : child,
      // The old photo turns to its edge, then the new one turns up.
      PhotoAnimation.flip => _halfAndHalf(turning),
      PhotoAnimation.cube => turning,
      PhotoAnimation.spin => _appearing(0.35, 0.65, turning),
      PhotoAnimation.glitch => _halfAndHalf(
        GlitchPhoto(progress: _progress, child: child),
      ),
      // The pile moves its cards itself.
      PhotoAnimation.polaroid => child,
    };
  }

  /// The new photo comes in over the old one between two points of the change.
  Widget _appearing(double from, double to, Widget side) {
    if (!isIncoming) return side;
    final x = ((_progress - from) / (to - from)).clamp(0.0, 1.0);
    final isEven = from == 0 && to == 1;
    return Opacity(opacity: isEven ? x : x * x * (3 - 2 * x), child: side);
  }

  /// The old photo is there for the first half and the new one for the other.
  Widget _halfAndHalf(Widget side) =>
      Visibility.maintain(visible: isIncoming == _progress >= 0.5, child: side);
}
