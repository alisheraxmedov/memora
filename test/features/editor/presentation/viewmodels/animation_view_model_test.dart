import 'package:flutter_test/flutter_test.dart';
import 'package:memora/features/editor/domain/entities/photo_animation.dart';
import 'package:memora/features/editor/domain/entities/slideshow_timeline.dart';
import 'package:memora/features/editor/presentation/viewmodels/animation_view_model.dart';
import 'package:memora/features/editor/presentation/viewmodels/photos_view_model.dart';
import 'package:memora/features/editor/presentation/viewmodels/playback_view_model.dart';
import 'package:memora/features/editor/presentation/viewmodels/slideshow_provider.dart';

import '../../../../helpers/editor_fakes.dart';

void main() {
  group('AnimationViewModel', () {
    test('should play the change when an animation is chosen', () {
      // Arrange
      final container = EditorFakes().container();

      // Act
      container
          .read(animationViewModelProvider.notifier)
          .select(PhotoAnimation.flip);

      // Assert
      final playback = container.read(playbackViewModelProvider);
      expect(
        container.read(animationViewModelProvider).common,
        PhotoAnimation.flip,
      );
      expect(playback.isPlaying, isTrue);
      expect(playback.previewSeek?.position, SlideshowTimeline.beforeChange(1));
    });

    test('should change one photo when it is aimed at', () async {
      // Arrange
      final fakes = EditorFakes();
      final container = fakes.container();
      await fakes.pickPhotos(container, 4);
      final photos = container.read(photosViewModelProvider).photos;

      // Act
      container.read(animationViewModelProvider.notifier)
        ..aimAt(photos[2].id)
        ..select(PhotoAnimation.circle);

      // Assert
      final slideshow = container.read(slideshowProvider);
      expect(
        [for (final slide in slideshow.slides) slide.animation],
        [
          PhotoAnimation.dissolve,
          PhotoAnimation.dissolve,
          PhotoAnimation.circle,
          PhotoAnimation.dissolve,
        ],
      );
      expect(
        container.read(playbackViewModelProvider).previewSeek?.position,
        SlideshowTimeline.beforeChange(2),
      );
    });

    test('should change every photo when all are chosen again', () async {
      // Arrange
      final fakes = EditorFakes();
      final container = fakes.container();
      await fakes.pickPhotos(container, 3);
      final photos = container.read(photosViewModelProvider).photos;
      final viewModel = container.read(animationViewModelProvider.notifier)
        ..aimAt(photos[1].id)
        ..select(PhotoAnimation.circle);

      // Act
      viewModel
        ..aimAt(null)
        ..select(PhotoAnimation.push);

      // Assert
      final slideshow = container.read(slideshowProvider);
      expect(
        {for (var i = 0; i < slideshow.length; i++) slideshow.animationOf(i)},
        {PhotoAnimation.push},
      );
    });

    test('should move with the photo when the order changes', () async {
      // Arrange
      final fakes = EditorFakes();
      final container = fakes.container();
      await fakes.pickPhotos(container, 3);
      final photos = container.read(photosViewModelProvider).photos;
      container.read(animationViewModelProvider.notifier)
        ..aimAt(photos[1].id)
        ..select(PhotoAnimation.circle);

      // Act
      container.read(photosViewModelProvider.notifier).move(1, 2);

      // Assert
      final slides = container.read(slideshowProvider).slides;
      expect(slides[2].path, 'p1');
      expect(slides[2].animation, PhotoAnimation.circle);
    });
  });
}
