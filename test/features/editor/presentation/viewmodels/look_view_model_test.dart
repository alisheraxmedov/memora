import 'package:flutter_test/flutter_test.dart';
import 'package:memora/features/editor/domain/entities/photo_filter.dart';
import 'package:memora/features/editor/domain/entities/photo_look.dart';
import 'package:memora/features/editor/presentation/viewmodels/look_view_model.dart';
import 'package:memora/features/editor/presentation/viewmodels/photos_view_model.dart';
import 'package:memora/features/editor/presentation/viewmodels/playback_view_model.dart';

import '../../../../helpers/editor_fakes.dart';

void main() {
  group('LookViewModel', () {
    test('should keep the filters when all photos get brighter', () async {
      // Arrange
      final fakes = EditorFakes();
      final container = fakes.container();
      await fakes.pickPhotos(container, 2);
      final photos = container.read(photosViewModelProvider).photos;
      final viewModel = container.read(lookViewModelProvider.notifier)
        ..aimAt(photos[1].id)
        ..selectFilter(PhotoFilter.mono);

      // Act
      viewModel
        ..aimAt(null)
        ..setBrightness(20);

      // Assert
      final looks = container.read(lookViewModelProvider);
      expect(looks.of(photos[0].id), const PhotoLook(brightness: 20));
      expect(
        looks.of(photos[1].id),
        const PhotoLook(filter: PhotoFilter.mono, brightness: 20),
      );
      expect(looks.isOwn(photos[1].id), isTrue);
    });

    test('should mark no filter when the photos differ', () async {
      // Arrange
      final fakes = EditorFakes();
      final container = fakes.container();
      await fakes.pickPhotos(container, 2);
      final ids = [
        for (final photo in container.read(photosViewModelProvider).photos)
          photo.id,
      ];

      // Act
      container.read(lookViewModelProvider.notifier)
        ..aimAt(ids[1])
        ..selectFilter(PhotoFilter.mono)
        ..aimAt(null);

      // Assert
      final looks = container.read(lookViewModelProvider);
      expect(looks.marked(ids, (look) => look.filter), isNull);
      expect(looks.marked(ids, (look) => look.brightness), 0);
    });

    test('should stop the preview at the photo that is aimed at', () async {
      // Arrange
      final fakes = EditorFakes();
      final container = fakes.container();
      await fakes.pickPhotos(container, 3);
      final photos = container.read(photosViewModelProvider).photos;

      // Act
      container.read(lookViewModelProvider.notifier).aimAt(photos[2].id);

      // Assert
      final playback = container.read(playbackViewModelProvider);
      expect(playback.isPlaying, isFalse);
      expect(
        playback.previewSeek?.position,
        const Duration(milliseconds: 6900),
      );
    });

    test('should mean the middle when the slider is close to it', () {
      // Arrange
      final container = EditorFakes().container();

      // Act
      container.read(lookViewModelProvider.notifier).setBrightness(-2);

      // Assert
      expect(container.read(lookViewModelProvider).common.brightness, 0);
    });
  });
}
