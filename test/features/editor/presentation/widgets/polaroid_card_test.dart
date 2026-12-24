import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:memora/features/editor/drawing/polaroid_art.dart';
import 'package:memora/features/editor/presentation/widgets/polaroid_card.dart';

void main() {
  group('PolaroidCard', () {
    testWidgets('should give the photo the window of the card', (tester) async {
      // Arrange
      const frame = Size(300, 600);
      const photo = Key('photo');

      // Act
      await tester.pumpWidget(
        const Center(
          child: SizedBox(
            width: 300,
            height: 600,
            child: PolaroidCard(
              index: 0,
              progress: 1,
              child: SizedBox.expand(key: photo),
            ),
          ),
        ),
      );

      // Assert
      final window = PolaroidArt.window(PolaroidArt.cardSize(frame));
      expect(tester.getSize(find.byKey(photo)), window.size);
    });
  });
}
