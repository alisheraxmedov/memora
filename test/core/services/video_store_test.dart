import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:memora/core/services/video_store.dart';

void main() {
  group('VideoStore', () {
    late Directory root;
    late VideoStore store;

    setUp(() {
      root = Directory.systemTemp.createTempSync('store');
      store = VideoStore(() async => root);
    });
    tearDown(() => root.deleteSync(recursive: true));

    Future<String> keep(DateTime createdAt) async {
      final video = File('${root.path}/new.mp4')..writeAsStringSync('video');
      final thumbnail = File('${root.path}/new.png')
        ..writeAsStringSync('picture');
      return store.keep(
        video: video.path,
        thumbnail: thumbnail.path,
        createdAt: createdAt,
        length: const Duration(seconds: 18),
      );
    }

    test('should remember a video when it is kept', () async {
      // Arrange
      final createdAt = DateTime(2026, 12, 23, 18, 30);

      // Act
      final path = await keep(createdAt);

      // Assert
      final video = (await store.all()).single;
      expect(video.path, path);
      expect(video.createdAt, createdAt);
      expect(video.length, const Duration(seconds: 18));
      expect(video.bytes, 5);
      expect(File(video.thumbnail).readAsStringSync(), 'picture');
      expect(File('${root.path}/new.mp4').existsSync(), isFalse);
    });

    test('should give the newest first', () async {
      // Arrange
      final old = await keep(DateTime(2026, 1, 5));
      final recent = await keep(DateTime(2026, 12, 5));

      // Act
      final videos = await store.all();

      // Assert
      expect([for (final video in videos) video.path], [recent, old]);
    });

    test('should leave nothing behind when a video is deleted', () async {
      // Arrange
      final path = await keep(DateTime(2026));

      // Act
      await store.delete(path);

      // Assert
      expect(await store.all(), isEmpty);
      expect(Directory('${root.path}/videos').listSync(), isEmpty);
    });
  });
}
