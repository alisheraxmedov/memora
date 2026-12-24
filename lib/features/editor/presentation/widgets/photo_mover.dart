import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/slideshow.dart';
import '../../drawing/frames/frame_art.dart';
import '../../drawing/polaroid_art.dart';
import '../viewmodels/photo_positions_view_model.dart';
import '../viewmodels/photos_view_model.dart';
import '../viewmodels/playback_view_model.dart';
import '../viewmodels/slideshow_provider.dart';
import 'photo_image.dart';

/// Lies over the preview and moves the photo inside its frame with a finger.
/// Taps go through it.
class PhotoMover extends ConsumerStatefulWidget {
  const PhotoMover({super.key});

  @override
  ConsumerState<PhotoMover> createState() => _PhotoMoverState();
}

class _PhotoMoverState extends ConsumerState<PhotoMover> {
  int _index = 0;

  /// How much of the photo does not fit into its window; null while no photo
  /// is held or its size is not known yet.
  Size? _spare;

  ImageStream? _stream;
  late final ImageStreamListener _listener = ImageStreamListener(
    _onImage,
    onError: (_, _) {}, // PhotoImage shows that it cannot be read.
  );

  Slideshow get _slideshow => ref.read(slideshowProvider);

  @override
  void dispose() {
    _letGo();
    super.dispose();
  }

  void _onStart(DragStartDetails details) {
    final photos = ref.read(photosViewModelProvider).photos;
    if (photos.isEmpty) return;
    _letGo();
    _index = ref
        .read(playbackViewModelProvider.notifier)
        .shownPhoto
        .clamp(0, photos.length - 1);
    ref.read(photosViewModelProvider.notifier).showStill(photos[_index].id);
    _stream = PhotoImage.provider(
      _slideshow.slides[_index].path,
      PhotoImage.previewHeight,
    ).resolve(createLocalImageConfiguration(context))..addListener(_listener);
  }

  void _onImage(ImageInfo info, bool isSynchronous) {
    final photo = Size(info.image.width / 1, info.image.height / 1);
    info.dispose();
    final window = _windowSize();
    final filled = applyBoxFit(BoxFit.cover, photo, window);
    final scale = filled.destination.width / filled.source.width;
    _spare = Size(
      photo.width * scale - window.width,
      photo.height * scale - window.height,
    );
  }

  /// Where the photo is seen: on the whole preview, in a frame or on a card.
  Size _windowSize() {
    final preview = context.size!;
    final box = _slideshow.isPolaroid(_index)
        ? PolaroidArt.window(PolaroidArt.cardSize(preview)).size
        : preview;
    final slide = _slideshow.slides[_index];
    final art = FrameArt.of(slide.frame, slide.caption);
    return art?.window(box).outerRect.size ?? box;
  }

  void _onUpdate(DragUpdateDetails details) {
    final photo = ref
        .read(photosViewModelProvider)
        .photos
        .elementAtOrNull(_index);
    final spare = _spare;
    if (photo == null || spare == null) return;
    ref
        .read(photoPositionsViewModelProvider.notifier)
        .place(
          photo.id,
          _slideshow.slides[_index].position.moved(
            details.delta.dx,
            details.delta.dy,
            spareWidth: spare.width,
            spareHeight: spare.height,
          ),
        );
  }

  void _letGo() {
    _stream?.removeListener(_listener);
    _stream = null;
    _spare = null;
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.translucent,
    excludeFromSemantics: true,
    onPanStart: _onStart,
    onPanUpdate: _onUpdate,
    onPanEnd: (_) => _letGo(),
    onPanCancel: _letGo,
  );
}
