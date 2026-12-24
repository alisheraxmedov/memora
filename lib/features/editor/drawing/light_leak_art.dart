import 'dart:math' as math;
import 'dart:ui';

/// Warm lights that move over the frame while the photos change. They follow
/// the lights of the encoder's own transition.
abstract final class LightLeakArt {
  static const double _gain = 2.2;

  static const List<_Light> _lights = [
    (Color(0xFFF27D2B), Offset(-0.2, 0.3), Offset(0.85, 0.5), 0.55, 0.8),
    (Color(0xFFBF363D), Offset(-0.1, -0.05), Offset(1.1, 0.1), 0.6, 0.3),
    (Color(0xFF8C7347), Offset(-0.3, 0.85), Offset(0.7, 0.7), 0.4, 0.4),
  ];

  /// [progress] is how far the change is, from 0 to 1.
  static void paint(Canvas canvas, Size size, double progress) {
    final wave = math.sin(math.pi * progress);
    final strength = math.min(1.0, _gain * wave * wave / 2);
    if (strength <= 0) return;
    for (final (color, from, to, reachX, reachY) in _lights) {
      final at = Offset.lerp(from, to, progress)!;
      final reach = size.longestSide;
      canvas
        ..save()
        ..translate(at.dx * size.width, at.dy * size.height)
        ..scale(reachX * reach, reachY * reach)
        ..drawCircle(
          Offset.zero,
          1,
          Paint()
            ..blendMode = BlendMode.screen
            ..shader = Gradient.radial(
              Offset.zero,
              1,
              [
                color.withValues(alpha: strength),
                color.withValues(alpha: strength * 0.45),
                color.withValues(alpha: 0),
              ],
              const [0, 0.45, 1],
            ),
        )
        ..restore();
    }
  }
}

/// The colour, where it moves from and to, and how far it reaches.
typedef _Light = (Color, Offset, Offset, double, double);
