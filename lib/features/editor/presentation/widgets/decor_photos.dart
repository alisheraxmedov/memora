import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../viewmodels/photos_view_model.dart';
import '../viewmodels/slideshow_provider.dart';
import 'photo_thumbnail.dart';

/// Chooses which photo the texts and icons go on.
class DecorPhotos extends ConsumerWidget {
  const DecorPhotos({super.key});

  static const double _ringSpace = 4;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(photosViewModelProvider);
    final slides = ref.watch(slideshowProvider).slides;
    return SizedBox(
      height: PhotoThumbnail.defaultSize + 2 * _ringSpace,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: _ringSpace,
        ),
        itemCount: state.photos.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final photo = state.photos[index];
          return PhotoThumbnail(
            key: ValueKey(photo.id),
            slide: slides[index],
            label: context.l10n.photoNumber(index + 1),
            background: Theme.of(context).colorScheme.surfaceContainer,
            isSelected: photo.id == state.selectedId,
            onTap: () =>
                ref.read(photosViewModelProvider.notifier).select(photo.id),
          );
        },
      ),
    );
  }
}
