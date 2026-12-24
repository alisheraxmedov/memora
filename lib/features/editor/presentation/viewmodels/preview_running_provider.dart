import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'editor_view_model.dart';
import 'photos_view_model.dart';
import 'playback_view_model.dart';

/// Whether the preview is moving right now.
final previewRunningProvider = Provider<bool>((ref) {
  final playback = ref.watch(playbackViewModelProvider);
  final hasPreview = ref.watch(
    editorViewModelProvider.select((stage) => stage.hasPreview),
  );
  final hasPhotos = ref.watch(
    photosViewModelProvider.select((photos) => !photos.isEmpty),
  );
  return playback.isPlaying &&
      playback.holds.isEmpty &&
      hasPreview &&
      hasPhotos;
});
