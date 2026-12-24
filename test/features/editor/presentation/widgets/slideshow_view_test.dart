import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:memora/features/editor/domain/entities/photo_animation.dart';
import 'package:memora/features/editor/domain/entities/photo_overlay.dart';
import 'package:memora/features/editor/domain/entities/slide.dart';
import 'package:memora/features/editor/domain/entities/slideshow.dart';
import 'package:memora/features/editor/presentation/widgets/photo_image.dart';
import 'package:memora/features/editor/presentation/widgets/polaroid_card.dart';
import 'package:memora/features/editor/presentation/widgets/slideshow_view.dart';

void main() {
  group('SlideshowView', () {
    Slideshow slideshowOf(List<PhotoAnimation> animations) => Slideshow([
      for (final (i, animation) in animations.indexed)
        Slide(path: 'p$i', animation: animation),
    ]);

    Future<void> pumpSlideshow(
      WidgetTester tester,
      Slideshow slideshow,
      Duration position,
    ) => tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            width: 90,
            height: 160,
            child: SlideshowView(
              slideshow: slideshow,
              moment: slideshow.timeline.at(position),
              decodeHeight: 100,
            ),
          ),
        ),
      ),
    );

    Future<void> pumpAt(
      WidgetTester tester,
      PhotoAnimation animation,
      Duration position,
    ) => pumpSlideshow(
      tester,
      slideshowOf([animation, animation, animation]),
      position,
    );

    List<String> shownPaths(WidgetTester tester) => [
      for (final photo in tester.widgetList<PhotoImage>(
        find.byType(PhotoImage),
      ))
        photo.path,
    ];

    testWidgets('should show one photo when nothing changes', (tester) async {
      // Act
      await pumpAt(tester, PhotoAnimation.dissolve, const Duration(seconds: 5));

      // Assert
      expect(shownPaths(tester), ['p1']);
    });

    testWidgets('should show both photos when one replaces another', (
      tester,
    ) async {
      // Act
      await pumpAt(
        tester,
        PhotoAnimation.push,
        const Duration(milliseconds: 3450),
      );

      // Assert
      final centers = [
        for (final photo in find.byType(PhotoImage).evaluate())
          tester.getCenter(find.byWidget(photo.widget)).dx,
      ];
      expect(shownPaths(tester), ['p0', 'p1']);
      expect(centers.last - centers.first, closeTo(90, 0.01));
    });

    testWidgets('should keep the pile when a polaroid falls', (tester) async {
      // Act
      await pumpAt(
        tester,
        PhotoAnimation.polaroid,
        const Duration(milliseconds: 6100),
      );

      // Assert
      expect(find.byType(PolaroidCard), findsNWidgets(3));
    });

    testWidgets('should drop a card over the photo when the pile begins', (
      tester,
    ) async {
      // Arrange
      final slideshow = slideshowOf([
        PhotoAnimation.push,
        PhotoAnimation.push,
        PhotoAnimation.polaroid,
      ]);

      // Act
      await pumpSlideshow(
        tester,
        slideshow,
        const Duration(milliseconds: 6300),
      );

      // Assert
      expect(shownPaths(tester), ['p1', 'p2']);
      expect(find.byType(PolaroidCard), findsOneWidget);
    });

    testWidgets('should move the whole pile when a photo pushes it out', (
      tester,
    ) async {
      // Arrange
      final slideshow = slideshowOf([
        PhotoAnimation.polaroid,
        PhotoAnimation.polaroid,
        PhotoAnimation.push,
      ]);

      // Act
      await pumpSlideshow(
        tester,
        slideshow,
        const Duration(milliseconds: 6450),
      );

      // Assert
      expect(shownPaths(tester), ['p0', 'p1', 'p2']);
      expect(tester.getCenter(find.byType(PolaroidCard).first).dx, 355);
    });

    testWidgets('should show the text with its photo', (tester) async {
      // Arrange
      final slideshow = Slideshow(const [
        Slide(
          path: 'p0',
          overlays: [PhotoOverlay.text(id: 0, content: 'Salom')],
        ),
        Slide(path: 'p1'),
      ]);

      // Act
      await pumpSlideshow(tester, slideshow, const Duration(seconds: 1));
      final before = find.text('Salom').evaluate().length;
      await pumpSlideshow(tester, slideshow, const Duration(seconds: 5));

      // Assert
      expect(before, 1);
      expect(find.text('Salom'), findsNothing);
    });

    for (final animation in PhotoAnimation.values) {
      testWidgets('should draw every step when using $animation', (
        tester,
      ) async {
        // Act
        for (var ms = 3000; ms <= 5400; ms += 150) {
          await pumpAt(tester, animation, Duration(milliseconds: ms));
        }

        // Assert
        expect(tester.takeException(), isNull);
      });
    }
  });
}
