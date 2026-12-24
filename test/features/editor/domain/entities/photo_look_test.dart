import 'package:flutter_test/flutter_test.dart';
import 'package:memora/features/editor/domain/entities/color_matrix.dart';
import 'package:memora/features/editor/domain/entities/photo_filter.dart';
import 'package:memora/features/editor/domain/entities/photo_look.dart';

void main() {
  group('PhotoLook', () {
    /// What a grey of 100 becomes, as red, green and blue.
    List<double> greyThrough(ColorMatrix matrix) => [
      for (var row = 0; row < 3; row++)
        (matrix.values[row * 5] +
                    matrix.values[row * 5 + 1] +
                    matrix.values[row * 5 + 2]) *
                100 +
            matrix.values[row * 5 + 4],
    ];

    test('should change nothing when it is plain', () {
      // Act
      final grey = greyThrough(const PhotoLook().matrix);

      // Assert
      expect(const PhotoLook().isPlain, isTrue);
      expect(grey, [100, 100, 100]);
    });

    test('should be darker when the brightness is below zero', () {
      // Act
      final grey = greyThrough(const PhotoLook(brightness: -30).matrix);

      // Assert
      expect(grey, everyElement(lessThan(100)));
    });

    test('should be brighter when the brightness is above zero', () {
      // Act
      final grey = greyThrough(const PhotoLook(brightness: 30).matrix);

      // Assert
      expect(grey, everyElement(greaterThan(100)));
    });

    test('should apply one change after the other when they are joined', () {
      // Arrange
      final twice = ColorMatrix.levels(red: 2, green: 2, blue: 2);
      final plusTen = ColorMatrix.levels(addRed: 10, addGreen: 10, addBlue: 10);

      // Act
      final grey = greyThrough(twice.then(plusTen));

      // Assert
      expect(grey, [210, 210, 210]);
    });

    for (final filter in PhotoFilter.values) {
      test('should keep the photo solid when using $filter', () {
        // Act
        final values = filter.matrix.values;

        // Assert
        expect(values, hasLength(20));
        expect(values.sublist(15), [0, 0, 0, 1, 0]);
      });
    }
  });
}
