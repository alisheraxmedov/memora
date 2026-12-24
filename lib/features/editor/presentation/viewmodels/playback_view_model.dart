import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'playback_hold.dart';
import 'playback_state.dart';
import 'seek_request.dart';

final playbackViewModelProvider =
    NotifierProvider<PlaybackViewModel, PlaybackState>(PlaybackViewModel.new);

/// Plays, pauses and moves the preview.
class PlaybackViewModel extends Notifier<PlaybackState> {
  /// False when the phone asks for less motion. A new video then waits for a
  /// tap.
  bool startsByItself = true;

  /// The photo in the preview now. It changes with the frames, so it is no
  /// part of the state.
  int shownPhoto = 0;

  @override
  PlaybackState build() => const PlaybackState();

  void toggle() => state = state.copyWith(isPlaying: !state.isPlaying);

  /// Plays from [position] because the person chose something to see.
  void playFrom(Duration position) {
    state = state.copyWith(isPlaying: true);
    seek(position);
  }

  /// Stops at [position] to show one photo.
  void stopAt(Duration position) {
    state = state.copyWith(isPlaying: false);
    seek(position);
  }

  /// Shows a new video from its start.
  void restart() {
    state = state.copyWith(isPlaying: startsByItself);
    seek(Duration.zero);
  }

  void seek(Duration position) {
    final request = SeekRequest(position);
    state = state.copyWith(previewSeek: request, musicSeek: request);
  }

  /// The pictures started again, so the music does too.
  void onPreviewLooped() =>
      state = state.copyWith(musicSeek: SeekRequest(Duration.zero));

  void hold(PlaybackHold reason) =>
      state = state.copyWith(holds: {...state.holds, reason});

  void release(PlaybackHold reason) =>
      state = state.copyWith(holds: {...state.holds}..remove(reason));
}
