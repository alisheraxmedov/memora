import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../domain/entities/photo_filter.dart';
import '../../domain/entities/photo_look.dart';
import '../../domain/entities/slide.dart';
import '../l10n/filter_text.dart';
import '../viewmodels/look_view_model.dart';
import '../viewmodels/photos_view_model.dart';
import 'brightness_slider.dart';
import 'photo_image.dart';
import 'photo_targets.dart';
import 'picture_tile.dart';
import 'sheet_frame.dart';
import 'slide_picture.dart';
import 'tile_row.dart';

/// The filters, shown on the person's own photo, and the brightness.
class FilterSheet extends ConsumerWidget {
  const FilterSheet({super.key, required this.bottomInset});

  /// The space to leave under the slider.
  final double bottomInset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photos = ref.watch(photosViewModelProvider.select((it) => it.photos));
    final choices = ref.watch(lookViewModelProvider);
    final viewModel = ref.read(lookViewModelProvider.notifier);
    final ids = [for (final photo in photos) photo.id];
    final filter = choices.marked(ids, (look) => look.filter);
    final brightness = choices.marked(ids, (look) => look.brightness);
    return SheetFrame(
      title: context.l10n.filter,
      child: Column(
        children: [
          PhotoTargets(choices: choices, onAim: viewModel.aimAt),
          const SizedBox(height: 6),
          if (photos.isNotEmpty)
            Expanded(
              child: TileRow(
                tileWidth: 66,
                children: [
                  for (final option in PhotoFilter.values)
                    PictureTile(
                      label: option.label(context.l10n),
                      isSelected: option == filter,
                      onTap: () => viewModel.selectFilter(option),
                      child: SlidePicture(
                        slide: Slide(
                          path: photos
                              .firstWhere(
                                (photo) => photo.id == choices.targetId,
                                orElse: () => photos.first,
                              )
                              .path,
                          look: PhotoLook(
                            filter: option,
                            brightness: brightness ?? 0,
                          ),
                        ),
                        decodeHeight: PhotoImage.thumbnailHeight,
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 6),
          Padding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, bottomInset),
            child: BrightnessSlider(
              value: brightness ?? choices.common.brightness,
              onChanged: viewModel.setBrightness,
            ),
          ),
        ],
      ),
    );
  }
}
