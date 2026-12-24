import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/photo_filter.dart';
import '../../domain/entities/photo_look.dart';
import 'photo_choices.dart';
import 'photo_choices_view_model.dart';
import 'photos_view_model.dart';

final lookViewModelProvider =
    NotifierProvider<LookViewModel, PhotoChoices<PhotoLook>>(LookViewModel.new);

/// The filter and the brightness of the photos.
class LookViewModel extends PhotoChoicesViewModel<PhotoLook> {
  /// So near to the middle, the slider means the middle.
  static const int _snap = 3;

  @override
  PhotoChoices<PhotoLook> build() => const PhotoChoices(common: PhotoLook());

  /// Changes only the filter; the brightness of every photo stays.
  void selectFilter(PhotoFilter filter) =>
      change((look) => look.copyWith(filter: filter));

  /// Changes only the brightness; the filter of every photo stays.
  void setBrightness(int brightness) {
    final value = brightness.abs() < _snap ? 0 : brightness;
    change((look) => look.copyWith(brightness: value));
  }

  @override
  void showTarget() {
    if (state.targetId case final target?) {
      ref.read(photosViewModelProvider.notifier).showStill(target);
    }
  }
}
