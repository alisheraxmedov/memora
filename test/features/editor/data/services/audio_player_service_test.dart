import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:memora/features/editor/data/services/audio_player_service.dart';
import 'package:memora/features/editor/domain/entities/music_track.dart';

/// Says that it plays when the test tells it to, and counts the pauses.
class _FakeAudioPlayer extends Fake implements AudioPlayer {
  final StreamController<bool> playingChanges = StreamController();
  int pauses = 0;
  bool isDisposed = false;

  @override
  Stream<bool> get playingStream => playingChanges.stream;

  @override
  ProcessingState get processingState => ProcessingState.ready;

  @override
  Duration? get duration => null;

  @override
  Future<void> setLoopMode(LoopMode mode) async {}

  @override
  Future<Duration?> setUrl(
    String url, {
    Map<String, String>? headers,
    Duration? initialPosition,
    bool preload = true,
    dynamic tag,
  }) async => null;

  @override
  Future<void> play() async {}

  @override
  Future<void> pause() async => pauses++;

  @override
  Future<void> dispose() async => isDisposed = true;
}

void main() {
  group('AudioPlayerService', () {
    final track = MusicTrack.fromInternet(
      name: 'Bayram',
      url: 'https://example.com/bayram.mp3',
    );
    late _FakeAudioPlayer player;
    late AudioPlayerService service;

    setUp(() {
      player = _FakeAudioPlayer();
      service = AudioPlayerService(player);
    });

    /// What just_audio does by itself when an interruption ends.
    Future<void> playByItself() {
      player.playingChanges.add(true);
      return Future<void>.delayed(Duration.zero);
    }

    test('should pause when it plays without being asked', () async {
      // Act
      await playByItself();

      // Assert
      expect(player.pauses, 1);
    });

    test('should let it play when it was asked to', () async {
      // Arrange
      await service.play(track);

      // Act
      await playByItself();

      // Assert
      expect(player.pauses, 0);
    });

    test('should pause again when it resumes after a pause', () async {
      // Arrange
      await service.play(track);
      await service.pause();

      // Act
      await playByItself();

      // Assert
      expect(player.pauses, 2);
    });

    test('should stop listening when it is disposed', () async {
      // Act
      await service.dispose();

      // Assert
      expect(player.playingChanges.hasListener, isFalse);
      expect(player.isDisposed, isTrue);
    });
  });
}
