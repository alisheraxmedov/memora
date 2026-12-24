import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memora/features/editor/domain/entities/photo_overlay.dart';
import 'package:memora/features/editor/presentation/widgets/overlay_item.dart';

void main() {
  testWidgets('should keep its own weight when the phone asks for bold text', (
    tester,
  ) async {
    // Arrange
    const overlay = PhotoOverlay.text(id: 1, content: 'Salom');

    // Act
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(boldText: true),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: OverlayItem(overlay: overlay, photoWidth: 300),
        ),
      ),
    );

    // Assert
    final text = tester.widget<RichText>(find.byType(RichText));
    expect(text.text.style?.fontWeight, FontWeight(overlay.weight));
  });
}
