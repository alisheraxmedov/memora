import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:memora/features/editor/domain/entities/overlay_font.dart';
import 'package:memora/features/editor/domain/entities/photo_animation.dart';
import 'package:memora/features/editor/domain/entities/photo_overlay.dart';
import 'package:memora/features/editor/presentation/widgets/decor_canvas.dart';
import 'package:memora/features/editor/presentation/widgets/choice_pill.dart';
import 'package:memora/features/editor/presentation/widgets/color_dot.dart';
import 'package:memora/features/editor/presentation/widgets/decor_picture.dart';
import 'package:memora/features/editor/presentation/widgets/overlay_handle.dart';
import 'package:memora/features/editor/presentation/widgets/overlay_item.dart';

import '../../../../helpers/editor_fakes.dart';
import '../../../../helpers/pump_editor.dart';

void main() {
  group('EditorPage with a selected photo', () {
    late EditorFakes fakes;

    setUp(() => fakes = EditorFakes());

    Finder onCanvas(Finder finder) =>
        find.descendant(of: find.byType(DecorPicture), matching: finder);

    PhotoOverlay overlayOnCanvas(WidgetTester tester) =>
        tester.widget<OverlayItem>(onCanvas(find.byType(OverlayItem))).overlay;

    Finder handle(OverlayHandle handle) => find.byKey(ValueKey(handle));

    /// Moves two fingers from [from] by [by], one each way.
    Future<void> pinch(
      WidgetTester tester,
      (Offset, Offset) from,
      Offset by,
    ) async {
      final first = await tester.startGesture(from.$1);
      final second = await tester.startGesture(from.$2);
      for (var i = 0; i < 5; i++) {
        await first.moveBy(-by / 5);
        await second.moveBy(by / 5);
      }
      await first.up();
      await second.up();
      await tester.pump();
    }

    Future<void> selectPhoto(WidgetTester tester, int number) async {
      await tester.pumpEditor(fakes);
      await tester.pickPhotos(fakes, 3);
      await tester.tapAndPump(find.bySemanticsLabel('$number-rasm'));
    }

    Future<void> addText(WidgetTester tester, String text) async {
      await tester.tapAndPump(find.text('Matn'));
      await tester.enterText(find.byType(TextField), text);
      await tester.tapAndPump(
        find.descendant(of: find.byType(Dialog), matching: find.text('Tayyor')),
      );
    }

    testWidgets('should put the text on the photo when it is written', (
      tester,
    ) async {
      // Arrange
      await selectPhoto(tester, 1);

      // Act
      await addText(tester, 'Salom');

      // Assert
      expect(onCanvas(find.text('Salom')), findsOneWidget);
      expect(find.text('Matn va belgi'), findsOneWidget);
    });

    testWidgets('should add nothing when the text is empty', (tester) async {
      // Arrange
      await selectPhoto(tester, 1);

      // Act
      await addText(tester, '   ');

      // Assert
      expect(find.byType(OverlayItem), findsNothing);
      expect(find.byType(DecorCanvas), findsOneWidget);
    });

    testWidgets('should put the icon on the photo when it is chosen', (
      tester,
    ) async {
      // Arrange
      await selectPhoto(tester, 1);

      // Act
      await tester.tapAndPump(find.text('Belgi'));
      await tester.tapAndPump(find.text('🎂'));

      // Assert
      expect(onCanvas(find.text('🎂')), findsOneWidget);
    });

    testWidgets('should follow the finger when the text is dragged', (
      tester,
    ) async {
      // Arrange
      await selectPhoto(tester, 1);
      await addText(tester, 'Salom');

      // Act
      await tester.timedDrag(
        onCanvas(find.text('Salom')),
        const Offset(40, 90),
        const Duration(milliseconds: 300),
      );
      await tester.pump();

      // Assert
      final overlay = overlayOnCanvas(tester);
      expect(overlay.x, greaterThan(0.55));
      expect(overlay.y, greaterThan(0.6));
    });

    testWidgets('should grow and turn when two fingers are used', (
      tester,
    ) async {
      // Arrange
      await selectPhoto(tester, 1);
      await addText(tester, 'Hi');
      final center = tester.getCenter(onCanvas(find.text('Hi')));

      // Act
      await pinch(tester, (
        center - const Offset(40, 90),
        center + const Offset(40, -90),
      ), const Offset(40, -30));

      // Assert
      final overlay = overlayOnCanvas(tester);
      expect(overlay.scale, greaterThan(1.3));
      expect(overlay.rotation, lessThan(-0.1));
    });

    testWidgets('should grow when nothing is selected and the fingers are '
        'beside the photo', (tester) async {
      // Arrange
      await selectPhoto(tester, 1);
      await addText(tester, 'Hi');
      final photo = tester.getRect(find.byType(DecorPicture));
      await tester.tapAt(photo.topLeft + const Offset(30, 30));
      await tester.pump();
      final wasSelected = handle(OverlayHandle.resize).evaluate().isNotEmpty;

      // Act
      await pinch(tester, (
        photo.centerLeft + const Offset(20, 0),
        photo.centerRight + const Offset(10, 0),
      ), const Offset(40, 0));

      // Assert
      expect(wasSelected, isFalse);
      expect(overlayOnCanvas(tester).scale, greaterThan(1.2));
      expect(handle(OverlayHandle.resize), findsOneWidget);
    });

    testWidgets('should grow and turn when the corner is dragged', (
      tester,
    ) async {
      // Arrange
      await selectPhoto(tester, 1);
      await addText(tester, 'Salom');
      final center = tester.getCenter(onCanvas(find.text('Salom')));
      final corner = tester.getCenter(handle(OverlayHandle.resize));
      final arm = corner - center;

      // Act: twice as far, and a quarter turn.
      await tester.timedDragFrom(
        corner,
        Offset(-arm.dy, arm.dx) * 2 - arm,
        const Duration(milliseconds: 300),
      );
      await tester.pump();

      // Assert
      final overlay = overlayOnCanvas(tester);
      expect(overlay.scale, closeTo(2, 0.15));
      expect(overlay.rotation, closeTo(math.pi / 2, 0.15));
      expect((overlay.x, overlay.y), (0.5, 0.5));
    });

    testWidgets('should go on without a jump when one of two fingers is '
        'lifted', (tester) async {
      // Arrange
      await selectPhoto(tester, 1);
      await addText(tester, 'Salom');
      final center = tester.getCenter(onCanvas(find.text('Salom')));
      final first = await tester.startGesture(center);
      final second = await tester.startGesture(center + const Offset(0, 80));

      // Act
      await second.up();
      await first.moveBy(const Offset(0, 1));
      await first.up();
      await tester.pump();

      // Assert
      final overlay = overlayOnCanvas(tester);
      expect(overlay.scale, 1);
      expect(overlay.y, closeTo(0.5, 0.01));
    });

    testWidgets('should show buttons of one size when a text is selected', (
      tester,
    ) async {
      // Arrange
      await selectPhoto(tester, 1);

      // Act
      await addText(tester, 'Salom');

      // Assert
      final fonts = {
        for (final font in ['Oddiy', 'Klassik', 'Bayram', 'Qoʻlyozma'])
          tester.getSize(find.widgetWithText(ChoicePill, font)),
      };
      final colors = {
        for (final dot in find.byType(ColorDot).evaluate()) dot.size,
      };
      expect((fonts.length, colors.length), (1, 1));
    });

    testWidgets('should offer the text and the icon when no photo is '
        'selected', (tester) async {
      // Arrange
      await tester.pumpEditor(fakes);
      await tester.pickPhotos(fakes, 3);

      // Act
      await addText(tester, 'Salom');

      // Assert
      expect(onCanvas(find.text('Salom')), findsOneWidget);
    });

    testWidgets('should put the text on another photo when it is chosen', (
      tester,
    ) async {
      // Arrange
      await selectPhoto(tester, 1);
      await addText(tester, '');

      // Act
      await tester.tapAndPump(find.bySemanticsLabel('3-rasm'));
      await tester.tapAndPump(find.text('Matn qoʻshish'));
      await tester.enterText(find.byType(TextField), 'Salom');
      await tester.tapAndPump(
        find.descendant(of: find.byType(Dialog), matching: find.text('Tayyor')),
      );
      await tester.tapAndPump(find.text('Tayyor'));
      await tester.tapAndPump(find.text('Videoni tayyorlash'));

      // Assert
      final slides = fakes.video.projects.single.slideshow.slides;
      expect([for (final slide in slides) slide.overlays.length], [0, 0, 1]);
    });

    testWidgets('should change the letters and the colour when they are '
        'chosen', (tester) async {
      // Arrange
      await selectPhoto(tester, 1);
      await addText(tester, 'Salom');

      // Act
      await tester.tapAndPump(find.text('Klassik'));
      await tester.tapAndPump(find.bySemanticsLabel('3-rang'));

      // Assert
      final overlay = overlayOnCanvas(tester);
      expect(overlay.font, OverlayFont.classic);
      expect(overlay.color, isNot(PhotoOverlay.white));
    });

    testWidgets('should change the words when edit is tapped', (tester) async {
      // Arrange
      await selectPhoto(tester, 1);
      await addText(tester, 'Salom');

      // Act
      await tester.tapAndPump(handle(OverlayHandle.edit));
      await tester.enterText(find.byType(TextField), 'Xayr');
      await tester.tapAndPump(
        find.descendant(of: find.byType(Dialog), matching: find.text('Tayyor')),
      );

      // Assert
      expect(onCanvas(find.text('Xayr')), findsOneWidget);
      expect(find.text('Salom'), findsNothing);
    });

    testWidgets('should delete the text when delete is tapped', (tester) async {
      // Arrange
      await selectPhoto(tester, 1);
      await addText(tester, 'Salom');

      // Act
      await tester.tapAndPump(handle(OverlayHandle.delete));

      // Assert
      expect(find.byType(OverlayItem), findsNothing);
    });

    testWidgets('should make the video with the text and the animation of '
        'every photo', (tester) async {
      // Arrange
      await selectPhoto(tester, 2);
      await addText(tester, 'Salom');
      await tester.tapAndPump(find.text('Tayyor'));

      // Act
      await tester.tapAndPump(find.text('Animatsiya'));
      final title = find.text('1-rasmdan 2-rasmga oʻtish').evaluate().length;
      await tester.tapAndPump(find.text('Kub'));
      await tester.tapAndPump(find.text('Tayyor'));
      await tester.tapAndPump(find.text('Videoni tayyorlash'));

      // Assert
      final slides = fakes.video.projects.single.slideshow.slides;
      expect(title, 1);
      expect(slides[1].overlays.single.content, 'Salom');
      expect(slides[1].animation, PhotoAnimation.cube);
      expect(slides[2].animation, PhotoAnimation.dissolve);
    });

    testWidgets('should aim at every photo when the first one is selected', (
      tester,
    ) async {
      // Arrange
      await selectPhoto(tester, 1);

      // Act
      await tester.tapAndPump(find.text('Animatsiya'));
      await tester.tapAndPump(find.text('Kub'));
      await tester.tapAndPump(find.text('Tayyor'));
      await tester.tapAndPump(find.text('Videoni tayyorlash'));

      // Assert
      final slides = fakes.video.projects.single.slideshow.slides;
      expect(
        {for (final slide in slides.skip(1)) slide.animation},
        {PhotoAnimation.cube},
      );
    });

    testWidgets('should fit when the phone is small and the text large', (
      tester,
    ) async {
      // Arrange
      fakes.settings.language = null;
      tester.platformDispatcher
        ..localesTestValue = const [Locale('ru')]
        ..textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await tester.pumpEditor(fakes);
      tester.view.physicalSize = const Size(320, 568);
      await tester.pickPhotos(fakes, 3, button: 'Выбрать фото');

      // Act
      await tester.tapAndPump(find.bySemanticsLabel('Фото 2'));
      await tester.tapAndPump(find.text('Текст'));
      await tester.enterText(find.byType(TextField), 'Привет');
      await tester.tapAndPump(
        find.descendant(of: find.byType(Dialog), matching: find.text('Готово')),
      );
      await tester.tapAndPump(find.text('Готово'));
      await tester.tapAndPump(find.text('Анимация'));

      // Assert
      expect(tester.takeException(), isNull);
      expect(find.text('Маятник'), findsOneWidget);
    });
  });
}
