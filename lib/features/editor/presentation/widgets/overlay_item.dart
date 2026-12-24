import 'package:material_ui/material_ui.dart';

import '../../domain/entities/overlay_layout.dart';
import '../../domain/entities/photo_overlay.dart';
import '../../drawing/overlay_text.dart';

/// One text or icon with its centre at the top left corner of its place.
class OverlayItem extends StatelessWidget {
  const OverlayItem({
    super.key,
    required this.overlay,
    required this.photoWidth,
  });

  final PhotoOverlay overlay;
  final double photoWidth;

  @override
  Widget build(BuildContext context) => FractionalTranslation(
    translation: const Offset(-0.5, -0.5),
    child: Transform.rotate(
      angle: overlay.rotation,
      child: Transform.scale(
        scale: overlay.scale,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: photoWidth * OverlayLayout.maxWidth,
          ),
          // The text is a part of the picture: the text settings of the phone
          // do not change it, as they do not change the video.
          child: MediaQuery(
            data: (MediaQuery.maybeOf(context) ?? const MediaQueryData())
                .copyWith(boldText: false),
            child: Text(
              overlay.content,
              textAlign: TextAlign.center,
              textDirection: TextDirection.ltr,
              textScaler: TextScaler.noScaling,
              style: overlay.style(photoWidth),
            ),
          ),
        ),
      ),
    ),
  );
}
