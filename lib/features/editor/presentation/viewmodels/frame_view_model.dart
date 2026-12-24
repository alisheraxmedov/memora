import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/photo_frame.dart';
import 'photo_choices.dart';
import 'photo_choices_view_model.dart';
import 'photos_view_model.dart';

final frameViewModelProvider =
    NotifierProvider<FrameViewModel, PhotoChoices<PhotoFrame>>(
      FrameViewModel.new,
    );

/// What the photos are framed in.
class FrameViewModel extends PhotoChoicesViewModel<PhotoFrame> {
  @override
  PhotoChoices<PhotoFrame> build() =>
      const PhotoChoices(common: PhotoFrame.none);

  void select(PhotoFrame frame) => change((_) => frame);

  @override
  void showTarget() {
    if (state.targetId case final target?) {
      ref.read(photosViewModelProvider.notifier).showStill(target);
    }
  }
}
