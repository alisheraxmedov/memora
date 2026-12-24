import 'package:flutter/painting.dart';

import 'frame_art.dart';

/// A plain white passe-partout with a thin line.
class WhiteFrame extends FrameArt {
  const WhiteFrame();

  static const double _margin = 0.075;
  static const double _line = 0.05;

  @override
  RRect window(Size size) =>
      FrameArt.inset(size, FrameArt.unit(size) * _margin, 0);

  @override
  void paint(Canvas canvas, Size size) {
    final unit = FrameArt.unit(size);
    paintBody(canvas, size, Paint()..color = const Color(0xFFFBFAF7));
    paintInnerShadow(canvas, size);
    canvas.drawRRect(
      FrameArt.inset(size, unit * _line, 0),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = unit * 0.004
        ..color = const Color(0xFFCFC9BC),
    );
  }
}
