import 'playback_hold.dart';
import 'seek_request.dart';

class PlaybackState {
  const PlaybackState({
    this.isPlaying = false,
    this.holds = const {},
    this.previewSeek,
    this.musicSeek,
  });

  /// What the person wants. The preview still waits while there are [holds].
  final bool isPlaying;
  final Set<PlaybackHold> holds;

  /// The last request to move the pictures, and the last to move the music.
  final SeekRequest? previewSeek;
  final SeekRequest? musicSeek;

  PlaybackState copyWith({
    bool? isPlaying,
    Set<PlaybackHold>? holds,
    SeekRequest? previewSeek,
    SeekRequest? musicSeek,
  }) => PlaybackState(
    isPlaying: isPlaying ?? this.isPlaying,
    holds: holds ?? this.holds,
    previewSeek: previewSeek ?? this.previewSeek,
    musicSeek: musicSeek ?? this.musicSeek,
  );
}
