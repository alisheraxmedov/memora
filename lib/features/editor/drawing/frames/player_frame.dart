import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../../../../core/extensions/clock_text.dart';
import '../../domain/entities/player_caption.dart';
import '../shape_paths.dart';
import 'frame_art.dart';

/// A music player with the photo as the cover of the song that plays.
class PlayerFrame extends FrameArt {
  const PlayerFrame(this.caption);

  static const Color _white = Color(0xFFFFFFFF);
  static const Color _faint = Color(0xB3FFFFFF);
  static const Color _accent = Color(0xFFFF4F7B);

  final PlayerCaption caption;

  @override
  bool get hasBackdrop => true;

  /// Everything is placed as on a tall screen, so a box of another shape is
  /// measured by the side that is too short.
  static double _unit(Size size) => math.min(size.width, size.height * 9 / 16);

  static double _left(Size size) => (size.width - _unit(size) * 0.8) / 2;

  @override
  RRect window(Size size) => RRect.fromRectAndRadius(
    Rect.fromLTRB(
      _left(size),
      size.height * 0.12,
      size.width - _left(size),
      size.height * 0.62,
    ),
    Radius.circular(_unit(size) * 0.055),
  );

  @override
  void paint(Canvas canvas, Size size) {
    final unit = _unit(size);
    final cover = window(size);
    canvas
      ..save()
      ..clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect((Offset.zero & size).inflate(1))
          ..addRRect(cover),
      )
      ..drawRect(
        (Offset.zero & size).inflate(1),
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x80000000), Color(0xC7000000)],
          ).createShader(Offset.zero & size),
      )
      ..drawRRect(
        cover.shift(Offset(0, unit * 0.025)),
        Paint()
          ..color = const Color(0x8C000000)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, unit * 0.045),
      )
      ..restore();
    _paintSound(canvas, Offset(size.width / 2, size.height * 0.066), unit);
    _paintSong(canvas, size, unit);
    _paintProgress(canvas, size, unit);
    _paintButtons(canvas, Offset(size.width / 2, size.height * 0.885), unit);
  }

  /// The bars that jump with the music, above the cover.
  static void _paintSound(Canvas canvas, Offset center, double unit) {
    const heights = [0.35, 0.7, 1.0, 0.55, 0.85, 0.45, 0.25];
    final step = unit * 0.024;
    for (final (i, height) in heights.indexed) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: center.translate((i - heights.length ~/ 2) * step, 0),
            width: step * 0.5,
            height: unit * 0.06 * height,
          ),
          Radius.circular(step),
        ),
        Paint()..color = _faint,
      );
    }
  }

  void _paintSong(Canvas canvas, Size size, double unit) {
    final left = _left(size);
    final heart = unit * 0.07;
    final width = unit * 0.8 - heart * 1.6;
    final hasArtist = caption.artist.isNotEmpty;
    _paintText(
      canvas,
      caption.title,
      Offset(left, size.height * (hasArtist ? 0.65 : 0.665)),
      width: width,
      size: unit * 0.062,
      color: _white,
      weight: FontWeight.w600,
    );
    if (hasArtist) {
      _paintText(
        canvas,
        caption.artist,
        Offset(left, size.height * 0.7),
        width: width,
        size: unit * 0.042,
        color: _faint,
      );
    }
    canvas.drawPath(
      ShapePaths.heart(
        Rect.fromLTWH(
          size.width - left - heart,
          size.height * 0.672,
          heart,
          heart * 0.92,
        ),
      ),
      Paint()..color = _accent,
    );
  }

  void _paintProgress(Canvas canvas, Size size, double unit) {
    final from = Offset(_left(size), size.height * 0.768);
    final to = Offset(size.width - from.dx, from.dy);
    final now = Offset.lerp(from, to, caption.progress)!;
    final line = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = unit * 0.012;
    canvas
      ..drawLine(from, to, line..color = const Color(0x4DFFFFFF))
      ..drawLine(from, now, line..color = _white)
      ..drawCircle(now, unit * 0.018, Paint()..color = _white);
    final y = from.dy + unit * 0.025;
    _paintText(
      canvas,
      caption.position.clock,
      Offset(from.dx, y),
      width: unit * 0.3,
      size: unit * 0.034,
      color: _faint,
    );
    _paintText(
      canvas,
      caption.length.clock,
      Offset(to.dx - unit * 0.3, y),
      width: unit * 0.3,
      size: unit * 0.034,
      color: _faint,
      align: TextAlign.right,
    );
  }

  static void _paintButtons(Canvas canvas, Offset center, double unit) {
    final paint = Paint()..color = _white;
    final radius = unit * 0.085;
    canvas.drawCircle(center, radius, paint);
    for (final side in const [-1.0, 1.0]) {
      canvas
        ..drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: center.translate(side * radius * 0.26, 0),
              width: radius * 0.24,
              height: radius * 0.8,
            ),
            Radius.circular(radius * 0.08),
          ),
          Paint()..color = const Color(0xFF141414),
        )
        ..save()
        ..translate(center.dx + side * unit * 0.21, center.dy)
        ..scale(side, 1);
      // Two arrows and a bar: to the next song, or mirrored to the last one.
      final step = unit * 0.036;
      for (final x in [-step, 0.0]) {
        canvas.drawPath(
          Path()..addPolygon([
            Offset(x, -step * 0.8),
            Offset(x + step, 0),
            Offset(x, step * 0.8),
          ], true),
          paint,
        );
      }
      canvas
        ..drawRect(
          Rect.fromLTRB(step, -step * 0.8, step * 1.22, step * 0.8),
          paint,
        )
        ..restore();
    }
  }

  static void _paintText(
    Canvas canvas,
    String text,
    Offset at, {
    required double width,
    required double size,
    required Color color,
    FontWeight weight = FontWeight.w400,
    TextAlign align = TextAlign.left,
  }) {
    TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontFamily: 'Google Sans Flex',
            fontFamilyFallback: const ['Google Sans Cyrillic'],
            fontSize: size,
            height: 1.25,
            fontWeight: weight,
            color: color,
          ),
        ),
        maxLines: 1,
        ellipsis: '…',
        textAlign: align,
        textDirection: TextDirection.ltr,
      )
      ..layout(minWidth: width, maxWidth: width)
      ..paint(canvas, at)
      ..dispose();
  }

  @override
  bool operator ==(Object other) =>
      other is PlayerFrame && other.caption == caption;

  @override
  int get hashCode => caption.hashCode;
}
