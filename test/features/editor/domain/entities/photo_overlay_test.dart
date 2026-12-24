import 'package:flutter_test/flutter_test.dart';
import 'package:memora/features/editor/domain/entities/photo_overlay.dart';

void main() {
  group('PhotoOverlay', () {
    const text = PhotoOverlay.text(id: 1, content: 'Salom');

    test('should keep its centre on the photo when it is dragged away', () {
      // Act
      final moved = text.transformed(dx: 2, dy: -3);

      // Assert
      expect((moved.x, moved.y), (1, 0));
    });

    test('should stay a size that can be caught when it is pinched', () {
      // Act
      final small = text.transformed(scaleBy: 0.001);
      final large = text.transformed(scaleBy: 1000);

      // Assert
      expect(small.scale, PhotoOverlay.minScale);
      expect(large.scale, PhotoOverlay.maxScale);
    });

    test('should stay in its place when only its words change', () {
      // Arrange
      final turned = text.transformed(dx: 0.2, rotateBy: 1, scaleBy: 2);

      // Act
      final changed = turned.restyled(content: 'Xayr');

      // Assert
      expect(changed.content, 'Xayr');
      expect((changed.x, changed.rotation, changed.scale), (0.7, 1, 2));
    });
  });
}
