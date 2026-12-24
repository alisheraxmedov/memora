import 'package:material_ui/material_ui.dart';

import '../../domain/entities/photo_animation.dart';
import '../../domain/entities/slideshow_moment.dart';
import '../../drawing/reveal_paths.dart';

/// Shows only the part of the new photo that is already uncovered.
class RevealClipper extends CustomClipper<Path> {
  const RevealClipper(this.animation, this.moment);

  final PhotoAnimation animation;
  final SlideshowMoment moment;

  @override
  Path getClip(Size size) =>
      RevealPaths.of(animation, moment, size) ??
      (Path()..addRect(Offset.zero & size));

  @override
  bool shouldReclip(RevealClipper oldClipper) =>
      oldClipper.animation != animation ||
      oldClipper.moment.time != moment.time;
}
