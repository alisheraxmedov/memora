import 'package:material_ui/material_ui.dart';

import '../../domain/entities/slide.dart';
import '../../drawing/frames/frame_art.dart';
import 'frame_painter.dart';
import 'photo_image.dart';

/// A photo in the colours and the frame chosen for it.
class FramedPhoto extends StatelessWidget {
  const FramedPhoto({
    super.key,
    required this.slide,
    required this.decodeHeight,
  });

  final Slide slide;
  final int decodeHeight;

  @override
  Widget build(BuildContext context) {
    final photo = PhotoImage(
      path: slide.path,
      decodeHeight: decodeHeight,
      look: slide.look,
      position: slide.position,
    );
    final art = FrameArt.of(slide.frame, slide.caption);
    if (art == null) return photo;
    return LayoutBuilder(
      builder: (context, constraints) {
        final window = art.window(constraints.biggest);
        return Stack(
          fit: StackFit.expand,
          children: [
            if (art.hasBackdrop)
              PhotoImage(
                path: slide.path,
                decodeHeight: FrameArt.backdropHeight,
                look: slide.look,
              ),
            Positioned.fromRect(
              rect: window.outerRect,
              child: ClipRRect(
                borderRadius: BorderRadius.all(window.tlRadius),
                child: photo,
              ),
            ),
            RepaintBoundary(child: CustomPaint(painter: FramePainter(art))),
          ],
        );
      },
    );
  }
}
