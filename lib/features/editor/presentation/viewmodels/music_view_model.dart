import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/errors/result.dart';
import '../../domain/entities/music_track.dart';
import '../../editor_providers.dart';
import 'music_state.dart';
import 'notice_view_model.dart';
import 'playback_hold.dart';
import 'playback_view_model.dart';

final musicViewModelProvider = NotifierProvider<MusicViewModel, MusicState>(
  MusicViewModel.new,
);

/// The music of the video.
class MusicViewModel extends Notifier<MusicState> {
  bool _isPicking = false;

  @override
  MusicState build() => const MusicState();

  /// Chooses [track] and plays it. A tap on the chosen one pauses it.
  void select(MusicTrack track) {
    final playback = ref.read(playbackViewModelProvider.notifier);
    if (track == state.track) {
      playback.toggle();
      return;
    }
    _setTrack(track, phoneTrack: state.phoneTrack);
    playback.playFrom(Duration.zero);
  }

  Future<void> pickFromPhone() async {
    if (_isPicking) return;
    _isPicking = true;
    final playback = ref.read(playbackViewModelProvider.notifier)
      ..hold(PlaybackHold.picker);
    final result = await ref.read(musicRepositoryProvider).pickFromPhone();
    _isPicking = false;
    if (!ref.mounted) return;
    playback.release(PlaybackHold.picker);
    switch (result) {
      case Ok(value: final track?):
        _setTrack(track, phoneTrack: track);
        playback.playFrom(Duration.zero);
      case Ok():
        break;
      case Error(:final error):
        ref.read(noticeViewModelProvider.notifier).show(error);
    }
  }

  /// Remembers how long [track] is, once it has been opened.
  void onOpened(MusicTrack track, Duration? length) {
    if (track != state.track || length == state.length) return;
    state = MusicState(
      track: track,
      phoneTrack: state.phoneTrack,
      length: length,
    );
  }

  /// Drops a track the phone cannot play, so that no video is made with it.
  void onUnplayable(MusicTrack track, AppFailure failure) {
    if (track != state.track) return;
    _setTrack(
      MusicTrack.silent,
      phoneTrack: track == state.phoneTrack ? null : state.phoneTrack,
    );
    ref.read(noticeViewModelProvider.notifier).show(failure);
  }

  void _setTrack(MusicTrack track, {required MusicTrack? phoneTrack}) =>
      state = MusicState(track: track, phoneTrack: phoneTrack);
}
