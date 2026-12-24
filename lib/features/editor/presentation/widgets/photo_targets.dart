import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../viewmodels/photo_choices.dart';
import '../viewmodels/photos_view_model.dart';
import '../viewmodels/slideshow_provider.dart';
import 'choice_pill.dart';
import 'photo_thumbnail.dart';
import 'selection_ring.dart';
import 'tile_row.dart';

/// Says which photos a sheet changes: all of them, or a single one. A dot
/// marks the photos that differ from the rest.
class PhotoTargets extends ConsumerWidget {
  const PhotoTargets({
    super.key,
    required this.choices,
    required this.onAim,
    this.skipsFirst = false,
  });

  static const double height = photoSize + 2 * SelectionRing.space;
  static const double photoSize = 48;

  final PhotoChoices<Object> choices;
  final void Function(int? photoId) onAim;

  /// For animations: the first photo replaces nothing, and the others are
  /// named after the change that brings them in.
  final bool skipsFirst;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photos = ref.watch(photosViewModelProvider.select((it) => it.photos));
    final slides = ref.watch(slideshowProvider).slides;
    return SizedBox(
      height: height,
      child: TileRow(
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 76),
            child: ChoicePill(
              label: context.l10n.animationAll,
              isSelected: choices.targetId == null,
              onTap: () => onAim(null),
            ),
          ),
          for (final (index, photo) in photos.indexed.skip(skipsFirst ? 1 : 0))
            PhotoThumbnail(
              key: ValueKey(photo.id),
              slide: slides[index],
              label: skipsFirst
                  ? context.l10n.animationBetween(index, index + 1)
                  : context.l10n.photoNumber(index + 1),
              size: photoSize,
              background: Theme.of(context).colorScheme.surfaceContainer,
              isSelected: photo.id == choices.targetId,
              hasDot: choices.isOwn(photo.id),
              onTap: () => onAim(photo.id),
            ),
        ],
      ),
    );
  }
}
