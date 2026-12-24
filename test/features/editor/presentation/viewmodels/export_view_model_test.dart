import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memora/core/errors/app_failure.dart';
import 'package:memora/core/errors/result.dart';
import 'package:memora/features/connection/presentation/viewmodels/connection_view_model.dart';
import 'package:memora/features/editor/domain/entities/photo_animation.dart';
import 'package:memora/features/editor/presentation/viewmodels/animation_view_model.dart';
import 'package:memora/features/editor/presentation/viewmodels/editor_stage.dart';
import 'package:memora/features/editor/presentation/viewmodels/editor_view_model.dart';
import 'package:memora/features/editor/presentation/viewmodels/export_state.dart';
import 'package:memora/features/editor/presentation/viewmodels/export_view_model.dart';
import 'package:memora/features/editor/presentation/viewmodels/music_view_model.dart';

import '../../../../helpers/editor_fakes.dart';
import '../../../../helpers/fake_online_music_repository.dart';
import '../../../../helpers/fake_video_repository.dart';

void main() {
  group('ExportViewModel', () {
    late EditorFakes fakes;
    late ProviderContainer container;
    late ExportViewModel viewModel;

    ExportState state() => container.read(exportViewModelProvider);
    EditorStage stage() => container.read(editorViewModelProvider);

    setUp(() async {
      fakes = EditorFakes();
      container = fakes.container();
      viewModel = container.read(exportViewModelProvider.notifier);
      await fakes.pickPhotos(container, 2);
      await container.pump();
    });

    test('should make the video from what was chosen', () async {
      // Arrange
      container
          .read(animationViewModelProvider.notifier)
          .select(PhotoAnimation.push);
      container
          .read(musicViewModelProvider.notifier)
          .select(FakeOnlineMusicRepository.calm);

      // Act
      final export = viewModel.start();
      fakes.video.finish();
      await export;

      // Assert
      final project = fakes.video.projects.single;
      expect(
        [for (final slide in project.slideshow.slides) slide.path],
        ['p0', 'p1'],
      );
      final slideshow = project.slideshow;
      expect(
        {for (var i = 0; i < slideshow.length; i++) slideshow.animationOf(i)},
        {PhotoAnimation.push},
      );
      expect(project.track, FakeOnlineMusicRepository.calm);
    });

    test('should not start when there is only one photo', () async {
      // Arrange
      final fakes = EditorFakes();
      final container = fakes.container();
      await fakes.pickPhotos(container, 1);

      // Act
      await container.read(exportViewModelProvider.notifier).start();

      // Assert
      expect(fakes.video.projects, isEmpty);
    });

    test('should show the progress while the video is made', () async {
      // Arrange
      final export = viewModel.start();

      // Act
      fakes.video.reportProgress(0.5);

      // Assert
      expect(stage(), EditorStage.exporting);
      expect(state().progress, closeTo(0.5, 0.01));
      expect(state().canCancel, isTrue);
      fakes.video.finish();
      await export;
    });

    test('should be done when the video is in the gallery', () async {
      // Act
      final export = viewModel.start();
      fakes.video.finish();
      await export;

      // Assert
      expect(stage(), EditorStage.done);
      expect(fakes.video.saveCount, 1);
    });

    test('should return to editing when cancelled', () async {
      // Arrange
      final export = viewModel.start();

      // Act
      viewModel.cancel();
      await export;

      // Assert
      expect(fakes.video.isCanceled, isTrue);
      expect(stage(), EditorStage.edit);
      expect(fakes.video.saveCount, 0);
    });

    test('should ignore progress when it comes after a cancel', () async {
      // Arrange
      final export = viewModel.start();
      viewModel.cancel();
      await export;

      // Act
      fakes.video.reportProgress(0.9);

      // Assert
      expect(state().progress, 0);
    });

    test('should show the failure when the video cannot be made', () async {
      // Act
      final export = viewModel.start();
      fakes.video.finish(const Result.error(StorageFullFailure()));
      await export;

      // Assert
      expect(stage(), EditorStage.failed);
      expect(state().failure, isA<StorageFullFailure>());
    });

    test('should only save again when saving was what failed', () async {
      // Arrange
      fakes.video.saveResult = const Result.error(GalleryPermissionFailure());
      final export = viewModel.start();
      fakes.video.finish();
      await export;
      fakes.video.saveResult = const Result.ok(null);

      // Act
      await viewModel.start();

      // Assert
      expect(stage(), EditorStage.done);
      expect(fakes.video.projects, hasLength(1));
      expect(fakes.video.saveCount, 2);
    });

    test('should make the video again when it was edited in between', () async {
      // Arrange
      fakes.video.saveResult = const Result.error(GalleryPermissionFailure());
      final first = viewModel.start();
      fakes.video.finish();
      await first;
      viewModel.returnToEdit();

      // Act
      final second = viewModel.start();
      fakes.video.finish();
      await second;

      // Assert
      expect(fakes.video.projects, hasLength(2));
    });

    test('should share the finished video', () async {
      // Arrange
      final export = viewModel.start();
      fakes.video.finish();
      await export;

      // Act
      await viewModel.share();

      // Assert
      expect(fakes.video.shared, [FakeVideoRepository.path]);
    });

    test('should start over when a new video is wanted', () async {
      // Arrange
      final export = viewModel.start();
      fakes.video.finish();
      await export;

      // Act
      viewModel.startNewVideo();

      // Assert
      expect(stage(), EditorStage.home);
      expect(state().videoPath, isNull);
    });

    test('should go on by itself when the internet is back', () async {
      // Arrange
      container.read(connectionViewModelProvider.notifier).resume();
      fakes.connection.internet = false;
      final export = viewModel.start();
      fakes.video.finish(const Result.error(NoInternetFailure()));
      await export;
      await container.pump();

      // Act
      fakes.connection.internet = true;
      await container.pump();

      // Assert
      expect(stage(), EditorStage.exporting);
      expect(fakes.video.projects, hasLength(2));
    });
  });
}
