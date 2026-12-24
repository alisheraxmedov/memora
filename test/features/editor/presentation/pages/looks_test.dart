import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:memora/features/editor/domain/entities/photo_filter.dart';
import 'package:memora/features/editor/domain/entities/photo_frame.dart';
import 'package:memora/features/editor/domain/entities/slide.dart';

import '../../../../helpers/editor_fakes.dart';
import '../../../../helpers/fake_online_music_repository.dart';
import '../../../../helpers/pump_editor.dart';

void main() {
  group('EditorPage looks', () {
    late EditorFakes fakes;

    setUp(() => fakes = EditorFakes());

    Future<List<Slide>> makeVideo(WidgetTester tester) async {
      await tester.tapAndPump(find.text('Tayyor'));
      await tester.tapAndPump(find.text('Videoni tayyorlash'));
      return fakes.video.projects.single.slideshow.slides;
    }

    testWidgets('should put the filter on every photo when all are chosen', (
      tester,
    ) async {
      // Arrange
      await tester.pumpEditor(fakes);
      await tester.pickPhotos(fakes, 3);

      // Act
      await tester.tapAndPump(find.text('Filter'));
      await tester.tapAndPump(find.text('Iliq'));
      final slides = await makeVideo(tester);

      // Assert
      expect(
        {for (final slide in slides) slide.look.filter},
        {PhotoFilter.warm},
      );
    });

    testWidgets('should make the photo darker when the slider goes left', (
      tester,
    ) async {
      // Arrange
      await tester.pumpEditor(fakes);
      await tester.pickPhotos(fakes, 2);

      // Act
      await tester.tapAndPump(find.text('Filter'));
      await tester.drag(find.byType(Slider), const Offset(-70, 0));
      final slides = await makeVideo(tester);

      // Assert
      expect(slides.first.look.brightness, isNegative);
      expect(slides.first.look.filter, PhotoFilter.original);
    });

    testWidgets('should frame only the photo that is selected', (tester) async {
      // Arrange
      await tester.pumpEditor(fakes);
      await tester.pickPhotos(fakes, 3);
      await tester.tapAndPump(find.bySemanticsLabel('2-rasm'));

      // Act
      await tester.tapAndPump(find.text('Ramka'));
      await tester.tapAndPump(find.text('Yurakchalar'));
      final slides = await makeVideo(tester);

      // Assert
      expect(
        [for (final slide in slides) slide.frame],
        [PhotoFrame.none, PhotoFrame.hearts, PhotoFrame.none],
      );
    });

    testWidgets('should name the song in the player frame', (tester) async {
      // Arrange
      await tester.pumpEditor(fakes);
      await tester.pickPhotos(fakes, 2);
      await tester.tapAndPump(find.text('Musiqa'));
      await tester.tapAndPump(find.text('Sokin oqshom'));
      await tester.tapAndPump(find.text('Tayyor'));

      // Act
      await tester.tapAndPump(find.text('Ramka'));
      await tester.tapAndPump(find.text('Pleyer'));
      final slides = await makeVideo(tester);

      // Assert
      final caption = slides.last.caption;
      expect(slides.last.frame, PhotoFrame.player);
      expect(caption.title, FakeOnlineMusicRepository.calm.name);
      expect(caption.position, const Duration(seconds: 4));
      expect(caption.length, const Duration(seconds: 6));
    });

    testWidgets('should say that the music repeats when it is short', (
      tester,
    ) async {
      // Arrange
      fakes.playback.length = const Duration(seconds: 5);
      await tester.pumpEditor(fakes);
      await tester.pickPhotos(fakes, 2);

      // Act
      await tester.tapAndPump(find.text('Musiqa'));
      await tester.tapAndPump(find.text('Bayram'));

      // Assert
      expect(find.textContaining('0:05'), findsOneWidget);
    });

    for (final (button, name) in [('Фильтр', 'Оригинал'), ('Рамка', 'Плеер')]) {
      testWidgets('should fit $button when the phone is small and the text '
          'large', (tester) async {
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
        await tester.tapAndPump(find.text(button));

        // Assert
        expect(tester.takeException(), isNull);
        expect(find.text(name), findsOneWidget);
      });
    }
  });
}
