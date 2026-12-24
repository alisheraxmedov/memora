import 'package:flutter/painting.dart';

import 'frame_art.dart';

/// A glowing tube over the photo, which is darker around it.
class NeonFrame extends FrameArt {
  const NeonFrame();

  static const double _margin = 0.075;

  @override
  RRect window(Size size) => FrameArt.inset(size, 0, 0);

  @override
  void paint(Canvas canvas, Size size) {
    final unit = FrameArt.unit(size);
    final box = Offset.zero & size;
    final tube = FrameArt.inset(size, unit * _margin, unit * 0.08);
    final glow = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFFF3DCB), Color(0xFF9B5CFF), Color(0xFF22E3FF)],
    ).createShader(box);
    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(box.inflate(1))
        ..addRRect(tube),
      Paint()..color = const Color(0xA6080614),
    );
    for (final (width, blur, alpha) in const [
      (0.05, 0.035, 0.75),
      (0.024, 0.012, 1.0),
    ]) {
      canvas.drawRRect(
        tube,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = unit * width
          ..shader = glow
          ..color = Color.fromRGBO(0, 0, 0, alpha)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, unit * blur),
      );
    }
    canvas
      ..drawRRect(
        tube,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = unit * 0.013
          ..shader = glow,
      )
      ..drawRRect(
        tube,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = unit * 0.006
          ..color = const Color(0xE6FFFFFF),
      );
  }
}
