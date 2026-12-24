import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../domain/entities/photo_look.dart';
import '../../domain/entities/photo_position.dart';
import '../../drawing/frames/frame_art.dart';

/// A photo from the phone filling its box, decoded no taller than
/// [decodeHeight] pixels. The size is fixed so that a box that grows or
/// shrinks does not decode the photo again.
class PhotoImage extends StatelessWidget {
  const PhotoImage({
    super.key,
    required this.path,
    required this.decodeHeight,
    this.look = const PhotoLook(),
    this.position = const PhotoPosition(),
  });

  static const int thumbnailHeight = 240;
  static const int tileHeight = 480;
  static const int previewHeight = 1280;

  /// The image of [PhotoImage], for loading it ahead of time.
  static ImageProvider provider(String path, int decodeHeight) =>
      ResizeImage(FileImage(File(path)), height: decodeHeight);

  final String path;
  final int decodeHeight;
  final PhotoLook look;
  final PhotoPosition position;

  @override
  Widget build(BuildContext context) {
    final image = Image(
      image: provider(path, decodeHeight),
      fit: BoxFit.cover,
      alignment: Alignment(position.x, position.y),
      width: double.infinity,
      height: double.infinity,
      gaplessPlayback: true,
      excludeFromSemantics: true,
      filterQuality: decodeHeight == FrameArt.backdropHeight
          ? FilterQuality.high
          : FilterQuality.medium,
      errorBuilder: (_, _, _) =>
          const Center(child: Icon(Icons.broken_image_outlined)),
    );
    if (look.isPlain) return image;
    return ColorFiltered(
      colorFilter: ColorFilter.matrix(look.matrix.values),
      child: image,
    );
  }
}
