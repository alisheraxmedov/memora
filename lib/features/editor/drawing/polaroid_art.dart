import 'dart:ui';

import '../domain/entities/polaroid_layout.dart';

/// The paper of a Polaroid card and its shadow on the table. The preview and
/// the export both use it.
abstract final class PolaroidArt {
  /// The size of a card in a video [frame].
  static Size cardSize(Size frame) => Size(
    frame.width * (1 - 2 * PolaroidLayout.left),
    frame.height * (1 - 2 * PolaroidLayout.top),
  );

  /// Where the photo goes on a [card].
  static Rect window(Size card) {
    final border = card.width * PolaroidLayout.border;
    return Rect.fromLTRB(
      border,
      border,
      card.width - border,
      card.height - card.width * PolaroidLayout.bottomBorder,
    );
  }

  /// Draws the shadow and the paper with the card's top left corner at the
  /// origin of the [canvas].
  static void paint(Canvas canvas, Size frame) {
    final card = Offset.zero & cardSize(frame);
    canvas
      ..drawRect(
        card.translate(0, frame.width * 0.008),
        Paint()
          ..color = const Color(0x59000000)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, frame.width * 0.015),
      )
      ..drawRect(card, Paint()..color = const Color(0xFFFFFFFF));
  }
}
