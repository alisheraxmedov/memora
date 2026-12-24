import 'package:material_ui/material_ui.dart';

import '../../drawing/frames/frame_art.dart';

/// Draws the frame of a photo over it.
class FramePainter extends CustomPainter {
  const FramePainter(this.art);

  final FrameArt art;

  @override
  void paint(Canvas canvas, Size size) => art.paint(canvas, size);

  @override
  bool shouldRepaint(FramePainter oldDelegate) => oldDelegate.art != art;
}
