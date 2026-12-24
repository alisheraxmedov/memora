import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../domain/entities/video_project.dart';
import '../viewmodels/photos_view_model.dart';

/// How many photos there are and how long the video is, next to the button
/// that removes the selected photo.
class PhotosHeader extends ConsumerWidget {
  const PhotosHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(photosViewModelProvider);
    final theme = Theme.of(context);
    return SizedBox(
      height: 44,
      child: Row(
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.photosSummary(
                      state.photos.length,
                      VideoProject.maxPhotos,
                      state.videoLength.inSeconds,
                    ),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (state.photos.length > 1)
                    Text(
                      context.l10n.reorderHint,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (state.hasSelection)
            IconButton(
              tooltip: context.l10n.removePhoto,
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: ref
                  .read(photosViewModelProvider.notifier)
                  .removeSelected,
            ),
        ],
      ),
    );
  }
}
