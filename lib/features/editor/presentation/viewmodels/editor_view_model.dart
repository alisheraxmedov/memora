import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'animation_view_model.dart';
import 'editor_stage.dart';
import 'frame_view_model.dart';
import 'look_view_model.dart';
import 'music_view_model.dart';
import 'overlays_view_model.dart';
import 'photo_choices_view_model.dart';
import 'photo_positions_view_model.dart';
import 'photos_view_model.dart';
import 'playback_view_model.dart';

final editorViewModelProvider = NotifierProvider<EditorViewModel, EditorStage>(
  EditorViewModel.new,
);

/// Moves the screen from one stage to another.
class EditorViewModel extends Notifier<EditorStage> {
  @override
  EditorStage build() {
    ref.listen(photosViewModelProvider.select((photos) => photos.isEmpty), (
      _,
      isEmpty,
    ) {
      if (!isEmpty && state == EditorStage.home) state = EditorStage.edit;
    });
    return EditorStage.home;
  }

  void openMusic() => _openSheet(EditorStage.music);

  /// Chooses the animation of the selected photo, or of all when there is none.
  void openAnimation() {
    final photos = ref.read(photosViewModelProvider);
    // The first photo replaces nothing, so it has no animation of its own.
    ref
        .read(animationViewModelProvider.notifier)
        .prepare(photos.selectedIndex > 0 ? photos.selectedId : null);
    _openSheet(EditorStage.animation);
  }

  /// Chooses the filter of the selected photo, or of all when there is none.
  void openFilter() {
    _aim(ref.read(lookViewModelProvider.notifier));
    _openSheet(EditorStage.filter);
  }

  /// Chooses the frame of the selected photo, or of all when there is none.
  void openFrame() {
    _aim(ref.read(frameViewModelProvider.notifier));
    _openSheet(EditorStage.frame);
  }

  /// Opens the selected photo to put texts and icons on it, or the one in the
  /// preview when none is selected.
  void openDecor() {
    final photos = ref.read(photosViewModelProvider);
    if (photos.isEmpty) return;
    if (!photos.hasSelection) {
      final shown = ref.read(playbackViewModelProvider.notifier).shownPhoto;
      ref
          .read(photosViewModelProvider.notifier)
          .select(photos.photos[shown.clamp(0, photos.photos.length - 1)].id);
    }
    state = EditorStage.decor;
  }

  void showEdit() {
    ref.read(overlaysViewModelProvider.notifier).select(null);
    state = EditorStage.edit;
  }

  void showExporting() => state = EditorStage.exporting;

  void showFailed() => state = EditorStage.failed;

  void showDone() => state = EditorStage.done;

  /// Leaves the video and starts over.
  void goHome() {
    state = EditorStage.home;
    ref
      ..invalidate(photosViewModelProvider)
      ..invalidate(musicViewModelProvider)
      ..invalidate(animationViewModelProvider)
      ..invalidate(lookViewModelProvider)
      ..invalidate(frameViewModelProvider)
      ..invalidate(photoPositionsViewModelProvider)
      ..invalidate(overlaysViewModelProvider);
  }

  void _aim(PhotoChoicesViewModel<Object> choices) {
    final selected = ref.read(photosViewModelProvider).selectedId;
    selected == null ? choices.prepare(null) : choices.aimAt(selected);
  }

  void _openSheet(EditorStage sheet) {
    ref.read(photosViewModelProvider.notifier).clearSelection();
    state = sheet;
  }
}
