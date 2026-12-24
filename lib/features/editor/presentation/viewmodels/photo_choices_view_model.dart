import 'package:flutter/foundation.dart' show protected;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'photo_choices.dart';
import 'photos_view_model.dart';

/// Changes one kind of thing on all photos, or on the one that is aimed at.
abstract class PhotoChoicesViewModel<T> extends Notifier<PhotoChoices<T>> {
  /// Says which photo the next change is for. Null means all photos.
  void aimAt(int? photoId) {
    prepare(photoId);
    showTarget();
  }

  /// The same as [aimAt], but leaves the preview where it is.
  void prepare(int? photoId) => state = state.aimedAt(photoId);

  @protected
  void change(T Function(T value) change) {
    state = state.changed(change);
    showTarget();
  }

  /// Moves the preview to where the change is seen: here, the photo aimed at.
  @protected
  void showTarget() {
    if (state.targetId case final target?) {
      ref.read(photosViewModelProvider.notifier).showStill(target);
    }
  }
}
