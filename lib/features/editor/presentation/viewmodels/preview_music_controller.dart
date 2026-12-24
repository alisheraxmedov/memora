import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/errors/result.dart';
import '../../../connection/presentation/viewmodels/connection_view_model.dart';
import '../../domain/entities/music_source.dart';
import '../../domain/entities/music_track.dart';
import '../../domain/repositories/music_playback_repository.dart';
import '../../editor_providers.dart';
import 'music_view_model.dart';
import 'playback_view_model.dart';
import 'preview_running_provider.dart';

final previewMusicControllerProvider =
    NotifierProvider<PreviewMusicController, void>(PreviewMusicController.new);

/// The track that should be heard right now, or null for silence.
final _audibleTrackProvider = Provider<MusicTrack?>((ref) {
  final track = ref.watch(musicViewModelProvider.select((it) => it.track));
  return ref.watch(previewRunningProvider) && !track.isSilent ? track : null;
});

/// Makes the music follow the preview. It has no state to show.
class PreviewMusicController extends Notifier<void> {
  late MusicPlaybackRepository _music;

  @override
  void build() {
    _music = ref.watch(musicPlaybackRepositoryProvider);
    ref
      ..listen(_audibleTrackProvider, (_, track) => unawaited(_play(track)))
      ..listen(playbackViewModelProvider.select((it) => it.musicSeek), (
        _,
        request,
      ) {
        if (request != null) unawaited(_music.seek(request.position));
      })
      ..onInternetReturn(() {
        final track = ref.read(_audibleTrackProvider);
        if (track?.source == MusicSource.internet) unawaited(_play(track));
      });
  }

  Future<bool> _isOnline() =>
      ref.read(connectionViewModelProvider.notifier).check();

  Future<void> _play(MusicTrack? track) async {
    if (track == null) {
      await _music.pause();
      return;
    }
    final result = await _music.play(track);
    if (!ref.mounted) return;
    final viewModel = ref.read(musicViewModelProvider.notifier);
    switch (result) {
      case Ok(:final value):
        viewModel.onOpened(track, value);
      case Error(:final error):
        var failure = error;
        if (error is NoInternetFailure) {
          // Without internet the choice stays, and is heard when it is back.
          if (!await _isOnline()) return;
          // With it, the song itself is what cannot be played.
          failure = const AudioUnreadableFailure();
        }
        if (ref.mounted) viewModel.onUnplayable(track, failure);
    }
  }
}
