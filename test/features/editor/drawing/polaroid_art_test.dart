import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:memora/features/editor/domain/entities/polaroid_layout.dart';
import 'package:memora/features/editor/drawing/polaroid_art.dart';

void main() {
  group('PolaroidArt', () {
    test('should leave the table around the card', () {
      // Act
      final card = PolaroidArt.cardSize(const Size(1000, 2000));

      // Assert
      expect(card.width, closeTo(1000 * (1 - 2 * PolaroidLayout.left), 1e-9));
      expect(card.height, closeTo(2000 * (1 - 2 * PolaroidLayout.top), 1e-9));
    });

    test('should leave a wider border under the photo', () {
      // Act
      final window = PolaroidArt.window(const Size(800, 1200));

      // Assert
      const border = 800 * PolaroidLayout.border;
      expect(
        window,
        const Rect.fromLTRB(
          border,
          border,
          800 - border,
          1200 - 800 * PolaroidLayout.bottomBorder,
        ),
      );
    });
  });
}
