import 'package:flutter/painting.dart';

import 'frame_art.dart';

/// A strip of film with holes along both sides.
class FilmFrame extends FrameArt {
  const FilmFrame();

  static const double _side = 0.115;
  static const double _end = 0.03;
  static const double _step = 0.098;

  @override
  bool get hasBackdrop => true;

  @override
  RRect window(Size size) {
    final unit = FrameArt.unit(size);
    return RRect.fromLTRBR(
      unit * _side,
      unit * _end,
      size.width - unit * _side,
      size.height - unit * _end,
      Radius.circular(unit * 0.022),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final unit = FrameArt.unit(size);
    final count = (size.height / (unit * _step)).round();
    final step = size.height / count;
    final hole = Size(unit * 0.056, step * 0.52);
    final holes = Path();
    for (var i = 0; i < count; i++) {
      for (final x in [unit * _side / 2, size.width - unit * _side / 2]) {
        holes.addRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(x, step * (i + 0.5)),
              width: hole.width,
              height: hole.height,
            ),
            Radius.circular(unit * 0.012),
          ),
        );
      }
    }
    // What is behind the film is seen through its holes.
    canvas
      ..drawPath(
        Path.combine(
          PathOperation.difference,
          FrameArt.outside(size, window(size)),
          holes,
        ),
        Paint()..color = const Color(0xFF141210),
      )
      ..drawPath(holes, Paint()..color = const Color(0x8CEDE6D8));
  }
}
