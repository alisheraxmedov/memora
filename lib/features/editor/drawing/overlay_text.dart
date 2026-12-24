import 'package:flutter/painting.dart';

import '../../../core/theme/overlay_text_style.dart';
import '../domain/entities/overlay_layout.dart';
import '../domain/entities/photo_overlay.dart';

/// The letters of a text or an icon on a photo [photoWidth] wide.
extension OverlayText on PhotoOverlay {
  TextStyle style(double photoWidth) => overlayTextStyle(
    size: photoWidth * sizeRatio,
    color: Color(color),
    family: family,
    weight: weight,
  );

  /// The words laid out on the photo. The caller disposes it.
  TextPainter painter(double photoWidth) => TextPainter(
    text: TextSpan(text: content, style: style(photoWidth)),
    textAlign: TextAlign.center,
    textDirection: TextDirection.ltr,
  )..layout(maxWidth: photoWidth * OverlayLayout.maxWidth);

  /// How much room it takes on the photo before it is turned.
  Size sizeOn(double photoWidth) {
    final laidOut = painter(photoWidth);
    final size = laidOut.size * scale;
    laidOut.dispose();
    return size;
  }
}
