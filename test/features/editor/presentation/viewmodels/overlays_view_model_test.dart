import 'package:flutter_test/flutter_test.dart';
import 'package:memora/features/editor/domain/entities/overlay_font.dart';
import 'package:memora/features/editor/presentation/viewmodels/editor_view_model.dart';
import 'package:memora/features/editor/presentation/viewmodels/overlays_view_model.dart';
import 'package:memora/features/editor/presentation/viewmodels/photos_view_model.dart';
import 'package:memora/features/editor/presentation/viewmodels/slideshow_provider.dart';

import '../../../../helpers/editor_fakes.dart';

void main() {
  group('OverlaysViewModel', () {
    test('should put the text on the selected photo only', () async {
      // Arrange
      final fakes = EditorFakes();
      final container = fakes.container();
      await fakes.pickPhotos(container, 2);
      final photos = container.read(photosViewModelProvider).photos;
      container
          .read(photosViewModelProvider.notifier)
          .toggleSelection(photos[1].id);

      // Act
      container.read(overlaysViewModelProvider.notifier).addText('Salom');

      // Assert
      final slides = container.read(slideshowProvider).slides;
      expect(slides[0].overlays, isEmpty);
      expect(slides[1].overlays.single.content, 'Salom');
    });

    test('should change only the selected text', () async {
      // Arrange
      final fakes = EditorFakes();
      final container = fakes.container();
      await fakes.pickPhotos(container, 2);
      final photo = container.read(photosViewModelProvider).photos.first;
      container
          .read(photosViewModelProvider.notifier)
          .toggleSelection(photo.id);
      final viewModel = container.read(overlaysViewModelProvider.notifier)
        ..addText('Bir')
        ..addText('Ikki');

      // Act
      viewModel
        ..setFont(OverlayFont.festive)
        ..setColor(0xFFFF0000);

      // Assert
      final overlays = container.read(overlaysViewModelProvider).on(photo.id);
      expect(overlays.first.font, OverlayFont.plain);
      expect(overlays.last.font, OverlayFont.festive);
      expect(overlays.last.color, 0xFFFF0000);
    });

    test('should remove the selected icon', () async {
      // Arrange
      final fakes = EditorFakes();
      final container = fakes.container();
      await fakes.pickPhotos(container, 2);
      final photo = container.read(photosViewModelProvider).photos.first;
      container
          .read(photosViewModelProvider.notifier)
          .toggleSelection(photo.id);
      final viewModel = container.read(overlaysViewModelProvider.notifier)
        ..addText('Bir')
        ..addIcon('🎂');

      // Act
      viewModel.removeSelected();

      // Assert
      final state = container.read(overlaysViewModelProvider);
      expect(state.on(photo.id).single.content, 'Bir');
      expect(state.selectedId, isNull);
    });

    test('should forget everything when a new video begins', () async {
      // Arrange
      final fakes = EditorFakes();
      final container = fakes.container();
      await fakes.pickPhotos(container, 2);
      final photo = container.read(photosViewModelProvider).photos.first;
      container
          .read(photosViewModelProvider.notifier)
          .toggleSelection(photo.id);
      container.read(overlaysViewModelProvider.notifier).addText('Eski');

      // Act
      container.read(editorViewModelProvider.notifier).goHome();
      await fakes.pickPhotos(container, 2);

      // Assert
      expect(container.read(slideshowProvider).slides.first.overlays, isEmpty);
    });
  });
}
