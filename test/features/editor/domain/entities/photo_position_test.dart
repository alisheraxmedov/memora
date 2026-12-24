import 'package:flutter_test/flutter_test.dart';
import 'package:memora/features/editor/domain/entities/photo_position.dart';

void main() {
  group('PhotoPosition', () {
    test('should show more of the left when the photo goes to the right', () {
      // Act
      final position = const PhotoPosition().moved(
        25,
        0,
        spareWidth: 100,
        spareHeight: 0,
      );

      // Assert
      expect(position, const PhotoPosition(x: -0.5));
    });

    test('should stop at the edge when the photo is moved too far', () {
      // Act
      final position = const PhotoPosition().moved(
        0,
        -900,
        spareWidth: 0,
        spareHeight: 100,
      );

      // Assert
      expect(position, const PhotoPosition(y: 1));
    });

    test('should stay when the whole photo is seen', () {
      // Act
      final position = const PhotoPosition().moved(
        40,
        40,
        spareWidth: 0,
        spareHeight: 0.4,
      );

      // Assert
      expect(position, const PhotoPosition());
    });
  });
}
