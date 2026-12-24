import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:memora/core/services/temporary_files.dart';

void main() {
  group('deleteOldTemporaryFiles', () {
    late Directory folder;
    late File file;
    late File inner;

    setUp(() {
      folder = Directory.systemTemp.createTempSync('temporary');
      file = File('${folder.path}/photo.jpg')..writeAsStringSync('a');
      inner = File('${folder.path}/export/video.mp4')
        ..createSync(recursive: true);
    });

    tearDown(() {
      if (folder.existsSync()) folder.deleteSync(recursive: true);
    });

    test('should remove files and folders older than a day', () async {
      // Act
      await deleteOldTemporaryFiles(
        folder: folder,
        now: DateTime.now().add(const Duration(days: 2)),
      );

      // Assert
      expect(folder.listSync(), isEmpty);
    });

    test('should keep what is new', () async {
      // Act
      await deleteOldTemporaryFiles(folder: folder);

      // Assert
      expect(file.existsSync(), isTrue);
      expect(inner.existsSync(), isTrue);
    });

    test('should do nothing when there is no folder', () async {
      await expectLater(
        deleteOldTemporaryFiles(folder: Directory('${folder.path}/none')),
        completes,
      );
    });
  });
}
