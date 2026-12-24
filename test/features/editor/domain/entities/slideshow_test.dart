import 'package:flutter_test/flutter_test.dart';
import 'package:memora/features/editor/domain/entities/photo_animation.dart';
import 'package:memora/features/editor/domain/entities/shot.dart';
import 'package:memora/features/editor/domain/entities/slide.dart';
import 'package:memora/features/editor/domain/entities/slideshow.dart';

void main() {
  group('Slideshow', () {
    Slideshow slideshowOf(List<PhotoAnimation> animations) => Slideshow([
      for (final animation in animations)
        Slide(path: 'p', animation: animation),
    ]);

    test('should give the first photo the look of the change after it', () {
      // Arrange
      final slideshow = slideshowOf([
        PhotoAnimation.push,
        PhotoAnimation.polaroid,
      ]);

      // Act
      final shots = slideshow.shots;

      // Assert
      expect(slideshow.animationOf(0), PhotoAnimation.polaroid);
      expect(shots, const [Shot(0, 1)]);
    });

    test('should join only the polaroids that follow each other', () {
      // Arrange
      final slideshow = slideshowOf([
        PhotoAnimation.zoom,
        PhotoAnimation.zoom,
        PhotoAnimation.polaroid,
        PhotoAnimation.polaroid,
        PhotoAnimation.flip,
        PhotoAnimation.polaroid,
      ]);

      // Act
      final shots = slideshow.shots;

      // Assert
      expect(shots, const [
        Shot(0, 0),
        Shot(1, 1),
        Shot(2, 3),
        Shot(4, 4),
        Shot(5, 5),
      ]);
      expect(slideshow.shotOf(3), const Shot(2, 3));
    });

    test('should keep every animation when the photos differ', () {
      // Act
      final slideshow = slideshowOf([
        PhotoAnimation.zoom,
        PhotoAnimation.zoom,
        PhotoAnimation.flip,
      ]);

      // Assert
      expect(
        [for (var i = 0; i < slideshow.length; i++) slideshow.animationOf(i)],
        [PhotoAnimation.zoom, PhotoAnimation.zoom, PhotoAnimation.flip],
      );
    });
  });
}
