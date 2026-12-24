import 'dart:math' as math;

import 'package:flutter/painting.dart';

import 'frame_art.dart';

/// A picture frame of four mouldings that meet in the corners, as on a wall:
/// of wood or of gold.
class MouldingFrame extends FrameArt {
  const MouldingFrame.wood()
    : _isWood = true,
      _colors = const [
        Color(0xFF3B2110),
        Color(0xFF8A5530),
        Color(0xFFA96E40),
        Color(0xFF7A4726),
        Color(0xFF4A2A15),
      ],
      _stops = const [0, 0.16, 0.45, 0.82, 1];

  const MouldingFrame.gold()
    : _isWood = false,
      _colors = const [
        Color(0xFF6E4A12),
        Color(0xFFF6DC8E),
        Color(0xFFC08A2E),
        Color(0xFFFFF0BF),
        Color(0xFFB07A22),
        Color(0xFFF3D27A),
        Color(0xFF7A5216),
      ],
      _stops = const [0, 0.14, 0.32, 0.5, 0.68, 0.86, 1];

  static const double _moulding = 0.095;

  /// The strip between the moulding and the photo.
  static const double _strip = 0.018;
  static const int _grains = 9;

  final bool _isWood;

  /// Across the moulding, from outside to inside.
  final List<Color> _colors;
  final List<double> _stops;

  @override
  RRect window(Size size) =>
      FrameArt.inset(size, FrameArt.unit(size) * (_moulding + _strip), 0);

  @override
  void paint(Canvas canvas, Size size) {
    final unit = FrameArt.unit(size);
    paintBody(
      canvas,
      size,
      Paint()
        ..color = _isWood ? const Color(0xFFD9B26A) : const Color(0xFFF7F0DF),
    );
    paintInnerShadow(canvas, size);
    final width = unit * _moulding;
    // Light falls from the top left.
    _paintSide(canvas, size.width, size.height, width, 0, 0x00000000);
    _paintSide(canvas, size.height, size.width, width, 1, 0x33000000);
    _paintSide(canvas, size.width, size.height, width, 2, 0x40000000);
    _paintSide(canvas, size.height, size.width, width, 3, 0x14000000);
    canvas.drawRect(
      (Offset.zero & size).deflate(width),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = unit * 0.005
        ..color = const Color(0x80000000),
    );
  }

  /// Draws one moulding, [length] long, as if it was the top one of a frame
  /// [depth] high, after [quarters] of a turn.
  void _paintSide(
    Canvas canvas,
    double length,
    double depth,
    double width,
    int quarters,
    int shade,
  ) {
    final isUpright = quarters.isOdd;
    final (w, h) = isUpright ? (depth, length) : (length, depth);
    canvas
      ..save()
      ..translate(w / 2, h / 2)
      ..rotate(quarters * math.pi / 2)
      ..translate(-length / 2, -depth / 2)
      ..clipPath(
        Path()..addPolygon([
          Offset.zero,
          Offset(length, 0),
          Offset(length - width, width),
          Offset(width, width),
        ], true),
      );
    final side = Rect.fromLTWH(0, 0, length, width);
    canvas.drawRect(
      side,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: _colors,
          stops: _stops,
        ).createShader(side),
    );
    if (_isWood) _paintGrain(canvas, length, width, quarters);
    canvas
      ..drawRect(side, Paint()..color = Color(shade))
      ..drawLine(
        Offset.zero,
        Offset(width, width),
        Paint()
          ..color = const Color(0x73000000)
          ..strokeWidth = width * 0.03,
      )
      ..restore();
  }

  void _paintGrain(Canvas canvas, double length, double width, int seed) {
    final random = math.Random(seed + 3);
    for (var i = 0; i < _grains; i++) {
      final y = width * (i + 0.3 + random.nextDouble() * 0.5) / _grains;
      final wave = width * 0.05 * random.nextDouble();
      final path = Path()..moveTo(0, y);
      final step = length / 4;
      for (var part = 0; part < 4; part++) {
        final bend = part.isEven ? wave : -wave;
        path.quadraticBezierTo(
          step * (part + 0.5),
          y + bend,
          step * (part + 1),
          y,
        );
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width * (0.012 + random.nextDouble() * 0.03)
          ..color = Color.fromRGBO(45, 22, 8, 0.2 + random.nextDouble() * 0.3),
      );
    }
  }
}
