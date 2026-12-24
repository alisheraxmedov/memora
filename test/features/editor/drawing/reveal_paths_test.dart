import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:memora/features/editor/domain/entities/photo_animation.dart';
import 'package:memora/features/editor/domain/entities/slideshow_moment.dart';
import 'package:memora/features/editor/drawing/reveal_paths.dart';

void main() {
  group('RevealPaths', () {
    const frame = Size(1080, 1920);
    const corners = [
      Offset(1, 1),
      Offset(1079, 1),
      Offset(1, 1919),
      Offset(1079, 1919),
    ];

    Path pathAt(PhotoAnimation animation, double time) => RevealPaths.of(
      animation,
      SlideshowMoment(
        index: 1,
        time: time,
        progress: time,
        sinceStart: Duration.zero,
      ),
      frame,
    )!;

    for (final animation in [
      PhotoAnimation.circle,
      PhotoAnimation.heart,
      PhotoAnimation.star,
      PhotoAnimation.clock,
      PhotoAnimation.pendulum,
    ]) {
      test('should cover the whole frame when $animation ends', () {
        // Act
        final path = pathAt(animation, 1);

        // Assert
        expect(
          [for (final corner in corners) path.contains(corner)],
          [true, true, true, true],
        );
      });

      test('should show nothing of the photo when $animation starts', () {
        // Act
        final path = pathAt(animation, 0);

        // Assert
        for (final corner in corners) {
          expect(path.contains(corner), isFalse);
        }
      });
    }

    test('should show the new photo left of the pendulum', () {
      // Act
      final path = pathAt(PhotoAnimation.pendulum, 1 / 6);

      // Assert
      expect(path.contains(const Offset(200, 900)), isTrue);
      expect(path.contains(const Offset(900, 900)), isFalse);
    });
  });
}
