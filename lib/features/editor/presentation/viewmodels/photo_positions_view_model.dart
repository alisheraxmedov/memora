import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/photo_position.dart';

final photoPositionsViewModelProvider =
    NotifierProvider<PhotoPositionsViewModel, Map<int, PhotoPosition>>(
      PhotoPositionsViewModel.new,
    );

/// Which part of each photo is seen, by photo id. A photo that was never moved
/// is not here.
class PhotoPositionsViewModel extends Notifier<Map<int, PhotoPosition>> {
  @override
  Map<int, PhotoPosition> build() => const {};

  void place(int photoId, PhotoPosition position) {
    if (state[photoId] == position) return;
    state = {...state, photoId: position};
  }
}
