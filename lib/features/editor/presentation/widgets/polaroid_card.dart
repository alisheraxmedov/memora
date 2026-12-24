import 'package:material_ui/material_ui.dart';

import '../../domain/entities/polaroid_layout.dart';
import '../../drawing/polaroid_art.dart';

/// One Polaroid card on the table, part of the way through its fall.
class PolaroidCard extends StatelessWidget {
  const PolaroidCard({
    super.key,
    required this.index,
    required this.progress,
    required this.child,
  });

  final int index;

  /// 0 is above the frame and 1 is in place.
  final double progress;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final start = PolaroidLayout.startTilt(index);
    final angle = start + (PolaroidLayout.tilt(index) - start) * progress;
    return LayoutBuilder(
      builder: (context, constraints) {
        final frame = constraints.biggest;
        final card = PolaroidArt.cardSize(frame);
        final window = PolaroidArt.window(card);
        return Center(
          child: Transform.translate(
            offset: Offset(
              0,
              -card.height * PolaroidLayout.drop * (1 - progress),
            ),
            child: Transform.rotate(
              angle: angle,
              child: SizedBox.fromSize(
                size: card,
                child: CustomPaint(
                  painter: _PaperPainter(frame),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      window.left,
                      window.top,
                      card.width - window.right,
                      card.height - window.bottom,
                    ),
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PaperPainter extends CustomPainter {
  const _PaperPainter(this.frame);

  final Size frame;

  @override
  void paint(Canvas canvas, Size size) => PolaroidArt.paint(canvas, frame);

  @override
  bool shouldRepaint(_PaperPainter oldDelegate) => oldDelegate.frame != frame;
}
