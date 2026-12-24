import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memora/core/errors/app_failure.dart';
import 'package:memora/core/errors/result.dart';
import 'package:memora/features/editor/presentation/viewmodels/notice_view_model.dart';
import 'package:memora/features/editor/presentation/viewmodels/photos_state.dart';
import 'package:memora/features/editor/presentation/viewmodels/photos_view_model.dart';
import 'package:memora/features/editor/presentation/viewmodels/playback_view_model.dart';

import '../../../../helpers/editor_fakes.dart';

void main() {
  group('PhotosViewModel', () {
    late EditorFakes fakes;
    late ProviderContainer container;
    late PhotosViewModel viewModel;

    PhotosState state() => container.read(photosViewModelProvider);
    List<String> paths() => [for (final photo in state().photos) photo.path];

    setUp(() {
      fakes = EditorFakes();
      container = fakes.container();
      viewModel = container.read(photosViewModelProvider.notifier);
    });

    test('should add photos after the old ones when picking again', () async {
      // Arrange
      await fakes.pickPhotos(container, 2);
      fakes.photos.picked = const Result.ok(['new']);

      // Act
      await viewModel.pick();

      // Assert
      expect(paths(), ['p0', 'p1', 'new']);
    });

    test('should ask only for the photos that still fit', () async {
      // Arrange
      await fakes.pickPhotos(container, 28);

      // Act
      await viewModel.pick();

      // Assert
      expect(fakes.photos.lastLimit, 2);
    });

    test('should keep 30 photos and say so when more are picked', () async {
      // Act
      await fakes.pickPhotos(container, 35);

      // Assert
      expect(state().photos, hasLength(30));
      expect(
        container.read(noticeViewModelProvider),
        isA<TooManyPhotosFailure>(),
      );
    });

    test('should change nothing when the picker is closed', () async {
      // Act
      await viewModel.pick();

      // Assert
      expect(state().isEmpty, isTrue);
      expect(container.read(noticeViewModelProvider), isNull);
    });

    test('should show the failure when photos cannot be opened', () async {
      // Arrange
      fakes.photos.picked = const Result.error(PhotosUnavailableFailure());

      // Act
      await viewModel.pick();

      // Assert
      expect(
        container.read(noticeViewModelProvider),
        const PhotosUnavailableFailure(),
      );
    });

    test('should hold the preview only while the picker is open', () async {
      // Act
      final picking = viewModel.pick();
      final heldWhilePicking = container
          .read(playbackViewModelProvider)
          .holds
          .isNotEmpty;
      await picking;

      // Assert
      expect(heldWhilePicking, isTrue);
      expect(container.read(playbackViewModelProvider).holds, isEmpty);
    });

    test('should bring back photos when the app was closed', () async {
      // Arrange
      fakes.photos.lost = const Result.ok(['lost']);

      // Act
      await viewModel.recoverLost();

      // Assert
      expect(paths(), ['lost']);
    });

    test('should show the photo when it is selected', () async {
      // Arrange
      await fakes.pickPhotos(container, 3);

      // Act
      viewModel.toggleSelection(state().photos[2].id);

      // Assert
      expect(state().selectedIndex, 2);
      expect(
        container.read(playbackViewModelProvider).previewSeek?.position,
        const Duration(milliseconds: 6900),
      );
    });

    test('should clear the selection when it is tapped again', () async {
      // Arrange
      await fakes.pickPhotos(container, 2);
      final id = state().photos.first.id;

      // Act
      viewModel
        ..toggleSelection(id)
        ..toggleSelection(id);

      // Assert
      expect(state().hasSelection, isFalse);
    });

    test('should take its new place when a photo is moved', () async {
      // Arrange
      await fakes.pickPhotos(container, 4);

      // Act
      viewModel.move(0, 2);

      // Assert
      expect(paths(), ['p1', 'p2', 'p0', 'p3']);
    });

    test('should keep the selection when another photo is moved', () async {
      // Arrange
      await fakes.pickPhotos(container, 3);
      viewModel.toggleSelection(state().photos.first.id);

      // Act
      viewModel.move(2, 0);

      // Assert
      expect(paths(), ['p2', 'p0', 'p1']);
      expect(state().selectedIndex, 1);
    });

    test('should remove only the selected photo', () async {
      // Arrange
      await fakes.pickPhotos(container, 3);
      viewModel.toggleSelection(state().photos[1].id);

      // Act
      viewModel.removeSelected();

      // Assert
      expect(paths(), ['p0', 'p2']);
      expect(state().hasSelection, isFalse);
    });
  });
}
