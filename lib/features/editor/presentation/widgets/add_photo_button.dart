import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../viewmodels/photos_view_model.dart';
import 'photo_thumbnail.dart';

/// Adds more photos. It is faint when the video is full, but still says why.
class AddPhotoButton extends ConsumerWidget {
  const AddPhotoButton({super.key});

  static const double _fullOpacity = 0.38;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFull = ref.watch(
      photosViewModelProvider.select((photos) => photos.room <= 0),
    );
    final colors = Theme.of(context).colorScheme;
    return Opacity(
      opacity: isFull ? _fullOpacity : 1,
      child: IconButton(
        tooltip: context.l10n.addPhoto,
        icon: const Icon(Icons.add_rounded),
        onPressed: ref.read(photosViewModelProvider.notifier).pick,
        style: IconButton.styleFrom(
          fixedSize: const Size.square(PhotoThumbnail.defaultSize),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(PhotoThumbnail.radius),
          ),
          backgroundColor: colors.surfaceContainerHighest,
          foregroundColor: colors.primary,
        ),
      ),
    );
  }
}
