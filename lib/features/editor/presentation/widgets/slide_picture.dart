import 'package:material_ui/material_ui.dart';

import '../../domain/entities/slide.dart';
import 'framed_photo.dart';
import 'overlay_layer.dart';

/// A photo with its frame, texts and icons.
class SlidePicture extends StatelessWidget {
  const SlidePicture({
    super.key,
    required this.slide,
    required this.decodeHeight,
  });

  final Slide slide;
  final int decodeHeight;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      FramedPhoto(slide: slide, decodeHeight: decodeHeight),
      if (slide.overlays.isNotEmpty) OverlayLayer(overlays: slide.overlays),
    ],
  );
}
