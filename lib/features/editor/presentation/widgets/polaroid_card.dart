import 'package:material_ui/material_ui.dart';

import '../../domain/entities/polaroid_layout.dart';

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
        final card = Size(
          frame.width * (1 - 2 * PolaroidLayout.left),
          frame.height * (1 - 2 * PolaroidLayout.top),
        );
        final border = card.width * PolaroidLayout.border;
        return Center(
          child: Transform.translate(
            offset: Offset(
              0,
              -card.height * PolaroidLayout.drop * (1 - progress),
            ),
            child: Transform.rotate(
              angle: angle,
              child: Container(
                width: card.width,
                height: card.height,
                padding: EdgeInsets.fromLTRB(
                  border,
                  border,
                  border,
                  card.width * PolaroidLayout.bottomBorder,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.35),
                      blurRadius: frame.width * 0.03,
                      offset: Offset(0, frame.width * 0.008),
                    ),
                  ],
                ),
                child: child,
              ),
            ),
          ),
        );
      },
    );
  }
}
