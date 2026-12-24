import 'package:material_ui/material_ui.dart';

import '../../domain/entities/pendulum_layout.dart';
import '../../domain/entities/photo_animation.dart';
import '../../domain/entities/slideshow_moment.dart';
import '../../drawing/light_leak_art.dart';
import '../../drawing/pendulum_art.dart';

/// What is drawn over both photos during a change: the pendulum between them
/// or the light that passes.
class ChangeOverlay extends StatelessWidget {
  const ChangeOverlay({
    super.key,
    required this.animation,
    required this.moment,
  });

  final PhotoAnimation animation;
  final SlideshowMoment moment;

  static bool isNeeded(PhotoAnimation animation) => switch (animation) {
    PhotoAnimation.pendulum || PhotoAnimation.light => true,
    _ => false,
  };

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _ChangePainter(animation, moment));
}

class _ChangePainter extends CustomPainter {
  const _ChangePainter(this.animation, this.moment);

  final PhotoAnimation animation;
  final SlideshowMoment moment;

  @override
  void paint(Canvas canvas, Size size) {
    if (animation == PhotoAnimation.light) {
      LightLeakArt.paint(canvas, size, moment.progress);
      return;
    }
    final picture = PendulumArt.sizeFor(size);
    canvas
      ..translate(size.width / 2, -size.height * PendulumLayout.pivotAbove)
      ..rotate(-PendulumLayout.angleAt(moment.time, size.aspectRatio))
      ..translate(-picture.width / 2, -picture.height / 2);
    PendulumArt.paint(canvas, size);
  }

  @override
  bool shouldRepaint(_ChangePainter oldDelegate) =>
      oldDelegate.animation != animation ||
      oldDelegate.moment.time != moment.time;
}
