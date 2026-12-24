import 'package:material_ui/material_ui.dart';

import 'overlay_frame.dart';

/// Draws the turned box around the selected text or icon.
class OverlayOutlinePainter extends CustomPainter {
  const OverlayOutlinePainter(this.frame, this.color);

  final OverlayFrame frame;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..translate(frame.center.dx, frame.center.dy)
      ..rotate(frame.rotation)
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: frame.size.width,
            height: frame.size.height,
          ),
          const Radius.circular(12),
        ),
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(OverlayOutlinePainter oldDelegate) =>
      oldDelegate.frame != frame || oldDelegate.color != color;
}
