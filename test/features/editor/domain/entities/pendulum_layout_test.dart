import 'package:flutter_test/flutter_test.dart';
import 'package:memora/features/editor/domain/entities/pendulum_layout.dart';

void main() {
  group('PendulumLayout', () {
    const aspect = 9 / 16;
    final widest = PendulumLayout.maxAngle(aspect);

    test('should swing right, left and right when the photos change', () {
      // Act
      final angles = [
        for (final time in [0.0, 1 / 3, 2 / 3, 1.0])
          PendulumLayout.angleAt(time, aspect),
      ];

      // Assert
      expect(angles[0], closeTo(-widest, 1e-9));
      expect(angles[1], closeTo(widest, 1e-9));
      expect(angles[2], closeTo(-widest, 1e-9));
      expect(angles[3], closeTo(widest, 1e-9));
    });

    test('should hang straight down when it is halfway of a swing', () {
      expect(PendulumLayout.angleAt(1 / 6, aspect), closeTo(0, 1e-9));
    });
  });
}
