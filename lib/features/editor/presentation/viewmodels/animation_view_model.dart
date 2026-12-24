import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/photo_animation.dart';
import '../../domain/entities/slideshow_timeline.dart';
import 'photo_choices.dart';
import 'photo_choices_view_model.dart';
import 'photos_view_model.dart';
import 'playback_view_model.dart';

final animationViewModelProvider =
    NotifierProvider<AnimationViewModel, PhotoChoices<PhotoAnimation>>(
      AnimationViewModel.new,
    );

/// How the photos of the video change: all in one way, or each in its own.
class AnimationViewModel extends PhotoChoicesViewModel<PhotoAnimation> {
  @override
  PhotoChoices<PhotoAnimation> build() =>
      const PhotoChoices(common: PhotoAnimation.dissolve);

  void select(PhotoAnimation animation) => change((_) => animation);

  /// Plays the animation from just before the change.
  @override
  void showTarget() {
    final target = state.targetId;
    final index = target == null
        ? 1
        : ref
              .read(photosViewModelProvider)
              .photos
              .indexWhere((photo) => photo.id == target);
    ref
        .read(playbackViewModelProvider.notifier)
        .playFrom(SlideshowTimeline.beforeChange(index));
  }
}
