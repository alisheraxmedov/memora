import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../domain/entities/photo_frame.dart';
import '../../domain/entities/slide.dart';
import '../l10n/frame_text.dart';
import '../viewmodels/frame_view_model.dart';
import '../viewmodels/photos_view_model.dart';
import '../viewmodels/slideshow_provider.dart';
import 'photo_image.dart';
import 'photo_targets.dart';
import 'picture_tile.dart';
import 'sheet_frame.dart';
import 'slide_picture.dart';
import 'tile_row.dart';

/// The frames, shown around the person's own photo.
class FrameSheet extends ConsumerWidget {
  const FrameSheet({super.key, required this.bottomInset});

  /// The space to leave under the tiles.
  final double bottomInset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photos = ref.watch(photosViewModelProvider.select((it) => it.photos));
    final slides = ref.watch(slideshowProvider).slides;
    final choices = ref.watch(frameViewModelProvider);
    final viewModel = ref.read(frameViewModelProvider.notifier);
    final selected = choices.marked([
      for (final photo in photos) photo.id,
    ], (frame) => frame);
    final target = photos.indexWhere((photo) => photo.id == choices.targetId);
    return SheetFrame(
      title: context.l10n.frame,
      hint: context.l10n.movePhotoHint,
      child: Column(
        children: [
          PhotoTargets(choices: choices, onAim: viewModel.aimAt),
          const SizedBox(height: 6),
          if (slides.elementAtOrNull(target < 0 ? 0 : target) case final shown?)
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: bottomInset),
                child: TileRow(
                  tileWidth: 78,
                  children: [
                    for (final frame in PhotoFrame.values)
                      PictureTile(
                        label: frame.label(context.l10n),
                        isSelected: frame == selected,
                        onTap: () => viewModel.select(frame),
                        child: SlidePicture(
                          slide: Slide(
                            path: shown.path,
                            position: shown.position,
                            look: shown.look,
                            caption: shown.caption,
                            frame: frame,
                          ),
                          decodeHeight: PhotoImage.tileHeight,
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
