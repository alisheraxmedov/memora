import 'package:material_ui/material_ui.dart';

import '../../domain/entities/photo_overlay.dart';
import 'overlay_item.dart';

/// The texts and icons of a photo, over the whole box of that photo.
class OverlayLayer extends StatelessWidget {
  const OverlayLayer({super.key, required this.overlays});

  final List<PhotoOverlay> overlays;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final size = constraints.biggest;
      return Stack(
        children: [
          for (final overlay in overlays)
            Positioned(
              key: ValueKey(overlay.id),
              left: overlay.x * size.width,
              top: overlay.y * size.height,
              child: OverlayItem(overlay: overlay, photoWidth: size.width),
            ),
        ],
      );
    },
  );
}
