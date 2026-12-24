import 'package:flutter/painting.dart';

/// The look of a text or an icon on a photo. The preview and the export both
/// use it, so a text looks the same in the finished video.
TextStyle overlayTextStyle({
  required double size,
  required Color color,
  String? family,
  int weight = 400,
}) => TextStyle(
  inherit: false,
  textBaseline: TextBaseline.alphabetic,
  fontFamily: family,
  fontFamilyFallback: const ['Google Sans Cyrillic'],
  fontSize: size,
  height: 1.2,
  color: color,
  fontWeight: FontWeight(weight),
  fontVariations: [FontVariation.weight(weight.toDouble())],
  shadows: [
    Shadow(
      color: const Color(0x66000000),
      blurRadius: size * 0.12,
      offset: Offset(0, size * 0.03),
    ),
  ],
);
