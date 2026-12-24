import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../domain/entities/animation_mood.dart';
import '../../domain/entities/photo_animation.dart';
import '../l10n/animation_text.dart';
import '../viewmodels/animation_view_model.dart';
import '../viewmodels/photos_view_model.dart';
import '../viewmodels/slideshow_provider.dart';
import 'animation_tile.dart';
import 'photo_targets.dart';
import 'sheet_frame.dart';

/// The animations in two groups, each one playing on the person's own photos,
/// for all photos or for one of them.
class AnimationSheet extends ConsumerStatefulWidget {
  const AnimationSheet({super.key});

  @override
  ConsumerState<AnimationSheet> createState() => _AnimationSheetState();
}

class _AnimationSheetState extends ConsumerState<AnimationSheet>
    with SingleTickerProviderStateMixin {
  /// A narrower phone shows one tile less in a row.
  static const double _narrow = 360;

  /// Shared by the tiles so that they change together.
  late final AnimationController _loop;

  @override
  void initState() {
    super.initState();
    _loop = AnimationController(
      vsync: this,
      duration: AnimationTile.loopLength,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _loop.value = 0.5;
    } else {
      unawaited(_loop.repeat());
    }
  }

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final slides = ref.watch(slideshowProvider).slides;
    final photos = ref.watch(photosViewModelProvider.select((it) => it.photos));
    final choices = ref.watch(animationViewModelProvider);
    final target = photos.indexWhere((photo) => photo.id == choices.targetId);
    final selected = choices.marked([
      for (final photo in photos.skip(1)) photo.id,
    ], (animation) => animation);
    final viewModel = ref.read(animationViewModelProvider.notifier);
    // The two photos that the choice is about.
    final pair = [
      if (slides.isNotEmpty) ...[
        slides[target < 1 ? 0 : target - 1],
        slides[target < 1 ? 1 % slides.length : target],
      ],
    ];
    final hint = theme.textTheme.labelMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return SheetFrame(
      title: l10n.animation,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (photos.length > 1) ...[
            PhotoTargets(
              choices: choices,
              onAim: viewModel.aimAt,
              skipsFirst: true,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
              child: Text(
                target < 1
                    ? l10n.animationForAll
                    : l10n.animationBetween(target, target + 1),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: hint,
              ),
            ),
          ],
          Expanded(
            child: CustomScrollView(
              slivers: [
                for (final mood in AnimationMood.values) ...[
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                    sliver: SliverToBoxAdapter(
                      child: Semantics(
                        header: true,
                        child: Text(mood.label(l10n), style: hint),
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverGrid.count(
                      crossAxisCount: MediaQuery.widthOf(context) < _narrow
                          ? 3
                          : 4,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 14,
                      childAspectRatio: 0.62,
                      children: [
                        for (final animation in PhotoAnimation.values)
                          if (animation.mood == mood)
                            AnimationTile(
                              animation: animation,
                              photos: pair,
                              loop: _loop,
                              isSelected: animation == selected,
                              onTap: () => viewModel.select(animation),
                            ),
                      ],
                    ),
                  ),
                ],
                SliverPadding(
                  padding: EdgeInsets.only(
                    bottom: 14 + MediaQuery.viewPaddingOf(context).bottom,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
