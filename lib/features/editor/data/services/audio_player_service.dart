import 'dart:async';

import 'package:just_audio/just_audio.dart';

import '../../domain/entities/music_source.dart';
import '../../domain/entities/music_track.dart';

/// Plays one looping track with just_audio.
interface class AudioPlayerService {
  AudioPlayerService(this._player);

  final AudioPlayer _player;

  MusicTrack? _source;
  Future<void>? _loading;
  int _request = 0;

  /// Loads [track] if it is not the current one, then plays it. A later
  /// [play] or [pause] wins over one that is still loading. Answers
  /// how long the track is, if that is known.
  Future<Duration?> play(MusicTrack track) async {
    final request = ++_request;
    try {
      // A player that lost the internet is idle and has to load again.
      if (_source != track || _isIdle) {
        _source = track;
        _loading = _load(track);
      }
      await _loading;
    } on PlayerInterruptedException {
      return null; // Another track took over.
    } on Exception {
      if (_source == track) _source = null;
      rethrow;
    }
    // The future of play() ends only when the sound does.
    if (request == _request) unawaited(_player.play());
    return _source == track ? _player.duration : null;
  }

  Future<void> pause() {
    _request++;
    return _player.pause();
  }

  Future<void> seek(Duration position) async {
    await _loading;
    final length = _player.duration?.inMicroseconds ?? 0;
    if (length == 0) return;
    await _player.seek(
      Duration(microseconds: position.inMicroseconds % length),
    );
  }

  bool get _isIdle =>
      _loading == null || _player.processingState == ProcessingState.idle;

  Future<void> dispose() => _player.dispose();

  Future<void> _load(MusicTrack track) async {
    await _player.setLoopMode(LoopMode.one);
    switch (track.source) {
      case MusicSource.phone:
        await _player.setFilePath(track.path);
      case MusicSource.internet:
        // Plays while the rest is still on its way.
        await _player.setUrl(track.path);
      case MusicSource.none:
        break;
    }
  }
}
