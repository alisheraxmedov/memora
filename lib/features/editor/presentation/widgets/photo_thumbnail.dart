import 'package:material_ui/material_ui.dart';

import '../../domain/entities/slide.dart';
import 'photo_image.dart';
import 'selection_ring.dart';
import 'slide_picture.dart';

/// A small square photo to choose. It is too small to show its frame.
class PhotoThumbnail extends StatelessWidget {
  const PhotoThumbnail({
    super.key,
    required this.slide,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.size = defaultSize,
    this.background,
    this.hasDot = false,
  });

  static const double defaultSize = 56;
  static const double radius = 16;
  static const double _dot = 8;

  final Slide slide;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final double size;

  /// The colour behind the thumbnail; the one of the page when it is null.
  final Color? background;

  /// Marks a photo that has its own setting.
  final bool hasDot;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox.square(
          dimension: size,
          child: SelectionRing(
            isSelected: isSelected,
            radius: radius,
            background: background ?? colors.surface,
            child: Stack(
              fit: StackFit.expand,
              children: [
                SlidePicture(
                  slide: Slide(
                    path: slide.path,
                    look: slide.look,
                    overlays: slide.overlays,
                  ),
                  decodeHeight: PhotoImage.thumbnailHeight,
                ),
                if (hasDot)
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      width: _dot,
                      height: _dot,
                      margin: const EdgeInsets.only(bottom: 5),
                      decoration: BoxDecoration(
                        color: colors.primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: colors.onPrimary),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
