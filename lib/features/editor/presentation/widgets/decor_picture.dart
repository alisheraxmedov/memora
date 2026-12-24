import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../viewmodels/photos_view_model.dart';
import '../viewmodels/slideshow_provider.dart';
import 'framed_photo.dart';
import 'overlay_layer.dart';
import 'photo_image.dart';

/// The selected photo as it is in the video, standing still, with its texts
/// and icons.
class DecorPicture extends ConsumerWidget {
  const DecorPicture({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photos = ref.watch(photosViewModelProvider);
    final slides = ref.watch(slideshowProvider).slides;
    if (!photos.hasSelection) return const SizedBox.shrink();
    final slide = slides[photos.selectedIndex];
    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: FramedPhoto(
            slide: slide,
            decodeHeight: PhotoImage.previewHeight,
          ),
        ),
        OverlayLayer(overlays: slide.overlays),
      ],
    );
  }
}
