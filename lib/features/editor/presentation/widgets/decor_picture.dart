import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../viewmodels/overlays_view_model.dart';
import '../viewmodels/photos_view_model.dart';
import 'overlay_layer.dart';
import 'photo_image.dart';

/// The selected photo with its texts and icons, standing still.
class DecorPicture extends ConsumerWidget {
  const DecorPicture({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photos = ref.watch(photosViewModelProvider);
    final overlays = ref.watch(overlaysViewModelProvider);
    if (!photos.hasSelection) return const SizedBox.shrink();
    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: PhotoImage(
            path: photos.photos[photos.selectedIndex].path,
            decodeHeight: PhotoImage.previewHeight,
          ),
        ),
        OverlayLayer(overlays: overlays.on(photos.selectedId)),
      ],
    );
  }
}
