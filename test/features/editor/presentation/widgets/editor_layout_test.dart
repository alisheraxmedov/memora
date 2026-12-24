import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:memora/features/editor/presentation/viewmodels/editor_stage.dart';
import 'package:memora/features/editor/presentation/widgets/editor_layout.dart';

void main() {
  group('EditorLayout', () {
    const screens = {
      'a small phone': (Size(320, 568), EdgeInsets.only(top: 20)),
      'a phone with buttons': (
        Size(360, 740),
        EdgeInsets.only(top: 24, bottom: 48),
      ),
      'a large phone': (Size(430, 932), EdgeInsets.only(top: 59, bottom: 34)),
      'a tablet': (Size(820, 1180), EdgeInsets.only(top: 24, bottom: 20)),
    };

    for (final MapEntry(key: name, value: (size, insets)) in screens.entries) {
      for (final stage in EditorStage.values) {
        if (stage == EditorStage.home) continue; // It has no preview.
        test('should keep the preview clear on $name when at $stage', () {
          // Arrange
          final layout = EditorLayout(
            stage: stage,
            screen: size,
            safeArea: insets,
          );

          // Act
          final preview = layout.preview;

          // Assert
          final controlsTop = size.height - layout.controlsHeight;
          expect(preview.top, greaterThan(layout.topBarTop));
          expect(preview.bottom, lessThanOrEqualTo(controlsTop));
          expect(preview.left, greaterThanOrEqualTo(16));
        });
      }
    }

    test('should put a round photo in the ring when a video is made', () {
      // Arrange
      final layout = EditorLayout(
        stage: EditorStage.exporting,
        screen: const Size(390, 844),
        safeArea: EdgeInsets.zero,
      );

      // Act
      final photo = layout.preview;

      // Assert
      expect(photo.width, photo.height);
      expect(layout.previewRadius, photo.width / 2);
      expect(layout.ring.center, photo.center);
    });
  });
}
