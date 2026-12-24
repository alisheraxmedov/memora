import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memora/features/editor/domain/entities/music_track.dart';
import 'package:memora/features/editor/domain/entities/photo_animation.dart';
import 'package:memora/features/editor/presentation/viewmodels/animation_view_model.dart';
import 'package:memora/features/editor/presentation/viewmodels/editor_stage.dart';
import 'package:memora/features/editor/presentation/viewmodels/editor_view_model.dart';
import 'package:memora/features/editor/presentation/viewmodels/music_view_model.dart';
import 'package:memora/features/editor/presentation/viewmodels/photos_view_model.dart';

import '../../../../helpers/editor_fakes.dart';
import '../../../../helpers/fake_online_music_repository.dart';

void main() {
  group('EditorViewModel', () {
    late EditorFakes fakes;
    late ProviderContainer container;
    late EditorViewModel viewModel;

    setUp(() {
      fakes = EditorFakes();
      container = fakes.container();
      viewModel = container.read(editorViewModelProvider.notifier);
    });

    test('should open editing when the first photos are picked', () async {
      // Act
      await fakes.pickPhotos(container, 2);
      await container.pump();

      // Assert
      expect(container.read(editorViewModelProvider), EditorStage.edit);
    });

    test('should stay home when no photo is picked', () async {
      // Act
      await fakes.pickPhotos(container, 0);
      await container.pump();

      // Assert
      expect(container.read(editorViewModelProvider), EditorStage.home);
    });

    test('should clear the selection when a sheet opens', () async {
      // Arrange
      await fakes.pickPhotos(container, 2);
      final photos = container.read(photosViewModelProvider).photos;
      container
          .read(photosViewModelProvider.notifier)
          .toggleSelection(photos.first.id);

      // Act
      viewModel.openMusic();

      // Assert
      expect(container.read(editorViewModelProvider), EditorStage.music);
      expect(container.read(photosViewModelProvider).hasSelection, isFalse);
    });

    test('should forget every choice when going home', () async {
      // Arrange
      await fakes.pickPhotos(container, 2);
      container
          .read(animationViewModelProvider.notifier)
          .select(PhotoAnimation.circle);
      container
          .read(musicViewModelProvider.notifier)
          .select(FakeOnlineMusicRepository.calm);

      // Act
      viewModel.goHome();

      // Assert
      expect(container.read(editorViewModelProvider), EditorStage.home);
      expect(container.read(photosViewModelProvider).isEmpty, isTrue);
      expect(container.read(musicViewModelProvider).track, MusicTrack.silent);
      expect(
        container.read(animationViewModelProvider).common,
        PhotoAnimation.dissolve,
      );
    });
  });
}
