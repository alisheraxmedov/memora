import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../viewmodels/photos_view_model.dart';
import '../viewmodels/slideshow_provider.dart';
import 'add_photo_button.dart';
import 'photo_drag_listener.dart';
import 'photo_thumbnail.dart';

/// The photos of the video in order, after a button that adds more. A photo
/// that is held can be moved to another place.
class PhotoStrip extends ConsumerWidget {
  const PhotoStrip({super.key});

  /// Room for the ring around the selected photo and for a lifted one.
  static const double _ringSpace = 4;
  static const double _gap = 8;

  /// How much larger a photo is while it is being moved.
  static final Tween<double> _lift = Tween(begin: 1, end: 1.1);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(photosViewModelProvider);
    final slides = ref.watch(slideshowProvider).slides;
    final viewModel = ref.read(photosViewModelProvider.notifier);
    return SizedBox(
      height: PhotoThumbnail.defaultSize + 2 * _ringSpace,
      child: ReorderableListView.builder(
        scrollDirection: Axis.horizontal,
        buildDefaultDragHandles: false,
        clipBehavior: Clip.none,
        padding: const EdgeInsets.fromLTRB(
          20,
          _ringSpace,
          20 - _gap,
          _ringSpace,
        ),
        header: const Padding(
          padding: EdgeInsets.only(right: _gap),
          child: AddPhotoButton(),
        ),
        itemCount: state.photos.length,
        onReorderStart: (_) => unawaited(HapticFeedback.mediumImpact()),
        onReorderItem: viewModel.move,
        proxyDecorator: (child, _, animation) =>
            ScaleTransition(scale: animation.drive(_lift), child: child),
        itemBuilder: (context, index) {
          final photo = state.photos[index];
          return PhotoDragListener(
            key: ValueKey(photo.id),
            index: index,
            child: Padding(
              padding: const EdgeInsets.only(right: _gap),
              child: PhotoThumbnail(
                slide: slides[index],
                label: context.l10n.photoNumber(index + 1),
                isSelected: photo.id == state.selectedId,
                onTap: () => viewModel.toggleSelection(photo.id),
              ),
            ),
          );
        },
      ),
    );
  }
}
