import 'dart:ui';

import '../domain/entities/pendulum_layout.dart';

/// A golden pendulum with its pivot in the middle of the canvas, hanging
/// straight down. It is turned around that middle to swing.
abstract final class PendulumArt {
  static const Color _light = Color(0xFFFFF1C4);
  static const Color _gold = Color(0xFFE2B45A);
  static const Color _dark = Color(0xFF8A5E1C);

  static const double _rodWidth = 0.016;

  /// The size of the whole picture for a video [frame].
  static Size sizeFor(Size frame) => Size(
    frame.width * PendulumLayout.bobRadius * 2.5,
    2 *
        (frame.height * PendulumLayout.length +
            frame.width * PendulumLayout.bobRadius * 1.25),
  );

  /// Draws it on a [canvas] as large as [sizeFor] the [frame].
  static void paint(Canvas canvas, Size frame) {
    final size = sizeFor(frame);
    final pivot = size.center(Offset.zero);
    final bob = pivot.translate(0, frame.height * PendulumLayout.length);
    final radius = frame.width * PendulumLayout.bobRadius;
    final half = frame.width * _rodWidth / 2;
    final rod = Rect.fromLTRB(
      pivot.dx - half,
      pivot.dy,
      pivot.dx + half,
      bob.dy,
    );
    canvas
      ..drawRect(
        rod.translate(half * 0.8, 0),
        Paint()
          ..color = const Color(0x59000000)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, half),
      )
      ..drawRect(
        rod,
        Paint()
          ..shader = Gradient.linear(
            rod.topLeft,
            rod.topRight,
            const [_dark, _light, _gold, _dark],
            const [0, 0.35, 0.6, 1],
          ),
      )
      ..drawCircle(
        bob.translate(0, radius * 0.08),
        radius,
        Paint()
          ..color = const Color(0x73000000)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.12),
      )
      ..drawCircle(
        bob,
        radius,
        Paint()
          ..shader = Gradient.radial(
            bob.translate(-radius * 0.35, -radius * 0.4),
            radius * 1.5,
            const [_light, _gold, _dark],
            const [0, 0.45, 1],
          ),
      )
      ..drawCircle(
        bob,
        radius * 0.78,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = radius * 0.05
          ..color = _dark.withValues(alpha: 0.55),
      );
  }
}
