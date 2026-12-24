import 'package:flutter/painting.dart';

import '../../domain/entities/photo_frame.dart';
import '../../domain/entities/player_caption.dart';
import 'confetti_frame.dart';
import 'film_frame.dart';
import 'flower_frame.dart';
import 'heart_frame.dart';
import 'moulding_frame.dart';
import 'neon_frame.dart';
import 'player_frame.dart';
import 'white_frame.dart';

/// Draws a frame around a photo. The preview and the export both use it, so a
/// frame looks the same in the finished video.
abstract class FrameArt {
  const FrameArt();

  /// Null when the photo has no frame.
  static FrameArt? of(PhotoFrame frame, PlayerCaption caption) =>
      switch (frame) {
        PhotoFrame.none => null,
        PhotoFrame.player => PlayerFrame(caption),
        PhotoFrame.hearts => const HeartFrame(),
        PhotoFrame.wood => const MouldingFrame.wood(),
        PhotoFrame.gold => const MouldingFrame.gold(),
        PhotoFrame.white => const WhiteFrame(),
        PhotoFrame.flowers => const FlowerFrame(),
        PhotoFrame.confetti => const ConfettiFrame(),
        PhotoFrame.film => const FilmFrame(),
        PhotoFrame.neon => const NeonFrame(),
      };

  /// Whether the photo is also behind the frame, large and out of focus.
  bool get hasBackdrop => false;

  /// The backdrop is decoded so small that it is out of focus when large.
  static const int backdropHeight = 20;

  /// Where the photo is seen.
  RRect window(Size size);

  /// Draws everything but the photo. Nothing of it may cover the [window], but
  /// for a soft shadow along the edge.
  void paint(Canvas canvas, Size size);

  /// The size to measure by, so that a frame fits a box of any shape.
  static double unit(Size size) =>
      size.width < size.height ? size.width : size.height;

  /// A window with the same [margin] on every side.
  static RRect inset(Size size, double margin, double radius) =>
      RRect.fromRectAndRadius(
        (Offset.zero & size).deflate(margin),
        Radius.circular(radius),
      );

  /// Everything in a box of [size] but the [hole].
  static Path outside(Size size, RRect hole) => Path()
    ..fillType = PathFillType.evenOdd
    // A little larger, so that no line of the photo is left at the edge.
    ..addRect((Offset.zero & size).inflate(1))
    ..addRRect(hole);

  /// Fills everything around the [window].
  void paintBody(Canvas canvas, Size size, Paint paint) =>
      canvas.drawPath(outside(size, window(size)), paint);

  /// A soft dark line where the photo goes under the frame.
  void paintInnerShadow(Canvas canvas, Size size) {
    final opening = window(size);
    final width = unit(size) * 0.012;
    canvas
      ..save()
      ..clipRRect(opening)
      ..drawRRect(
        opening.inflate(width / 2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width * 2
          ..color = const Color(0x8C000000)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, width),
      )
      ..restore();
  }
}
