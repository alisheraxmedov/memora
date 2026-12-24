import '../../domain/entities/music_track.dart';

class MusicState {
  const MusicState({
    this.track = MusicTrack.silent,
    this.phoneTrack,
    this.length,
  });

  final MusicTrack track;

  /// The track added from the phone. It stays listed when another is chosen.
  final MusicTrack? phoneTrack;

  /// How long [track] is; null until it has been opened.
  final Duration? length;

  /// Whether [track] ends before a video of this [video] length does, and so
  /// starts again.
  bool repeatsIn(Duration video) => length != null && length! < video;
}
