import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

/// A player that remembers what it was told instead of showing a video.
class FakeVideoPlayerPlatform extends VideoPlayerPlatform {
  bool isBroken = false;
  bool isPlaying = false;
  bool isDisposed = false;

  final StreamController<VideoEvent> _events = StreamController();

  @override
  Future<void> init() async {}

  @override
  Future<int?> createWithOptions(VideoCreationOptions options) async {
    if (isBroken) throw PlatformException(code: 'broken');
    _events.add(
      VideoEvent(
        eventType: VideoEventType.initialized,
        size: const Size(1080, 1920),
        duration: const Duration(seconds: 9),
      ),
    );
    return 1;
  }

  @override
  Stream<VideoEvent> videoEventsFor(int playerId) => _events.stream;

  @override
  Future<void> play(int playerId) async => isPlaying = true;

  @override
  Future<void> pause(int playerId) async => isPlaying = false;

  @override
  Future<void> dispose(int playerId) async => isDisposed = true;

  @override
  Future<void> setLooping(int playerId, bool looping) async {}

  @override
  Future<void> setVolume(int playerId, double volume) async {}

  @override
  Future<void> setPlaybackSpeed(int playerId, double speed) async {}

  @override
  Future<Duration> getPosition(int playerId) async => Duration.zero;

  @override
  Widget buildViewWithOptions(VideoViewOptions options) =>
      const SizedBox.expand();
}
