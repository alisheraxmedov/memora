import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// A photo torn into bands that jump to the sides, like a broken signal.
class GlitchPhoto extends StatelessWidget {
  const GlitchPhoto({super.key, required this.progress, required this.child});

  static const int _bands = 12;

  /// How many times the bands jump during one change.
  static const int _jumps = 13;

  /// The longest jump, as a part of the width.
  static const double _reach = 0.12;

  final double progress;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final strength = math.sin(math.pi * progress) * _reach;
    final jump = (progress * _jumps).floor();
    return Stack(
      fit: StackFit.expand,
      children: [
        child, // Seen where a band has moved away.
        for (var band = 0; band < _bands; band++)
          ClipRect(
            clipper: _BandClipper(band, _bands),
            child: FractionalTranslation(
              translation: Offset(strength * _shift(band, jump), 0),
              child: child,
            ),
          ),
      ],
    );
  }

  /// Looks random, but is the same every time: from -1 to 1.
  static double _shift(int band, int jump) {
    final x = math.sin(band * 12.9898 + jump * 78.233) * 43758.5453;
    return (x - x.floorToDouble()) * 2 - 1;
  }
}

class _BandClipper extends CustomClipper<Rect> {
  const _BandClipper(this.band, this.count);

  final int band;
  final int count;

  @override
  Rect getClip(Size size) => Rect.fromLTRB(
    0,
    size.height * band / count,
    size.width,
    size.height * (band + 1) / count,
  );

  @override
  bool shouldReclip(_BandClipper oldClipper) =>
      oldClipper.band != band || oldClipper.count != count;
}
