import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:memora/core/errors/app_failure.dart';
import 'package:memora/core/errors/result.dart';
import 'package:memora/features/editor/domain/entities/music_track.dart';
import 'package:memora/features/editor/domain/entities/photo_animation.dart';
import 'package:memora/features/editor/presentation/widgets/photo_drag_listener.dart';
import 'package:memora/features/editor/presentation/widgets/photo_thumbnail.dart';
import 'package:memora/features/editor/presentation/widgets/preview_player.dart';
import 'package:memora/features/editor/presentation/widgets/slideshow_view.dart';

import '../../../../helpers/editor_fakes.dart';
import '../../../../helpers/fake_video_repository.dart';
import '../../../../helpers/pump_editor.dart';

void main() {
  group('EditorPage', () {
    late EditorFakes fakes;

    setUp(() => fakes = EditorFakes());

    List<String> thumbnailPaths(WidgetTester tester) => [
      for (final thumbnail in tester.widgetList<PhotoThumbnail>(
        find.byType(PhotoThumbnail),
      ))
        thumbnail.slide.path,
    ];

    SlideshowView preview(WidgetTester tester) => tester.widget(
      find.descendant(
        of: find.byType(PreviewPlayer),
        matching: find.byType(SlideshowView),
      ),
    );

    Future<void> chooseMusic(WidgetTester tester) async {
      await tester.tapAndPump(find.text('Musiqa'));
      await tester.tapAndPump(find.text('Bayram'));
      await tester.tapAndPump(find.text('Tayyor'));
    }

    group('home', () {
      testWidgets('should ask for photos when the app opens', (tester) async {
        // Act
        await tester.pumpEditor(fakes);

        // Assert
        expect(find.text('Memora'), findsOneWidget);
        expect(
          find.text('Rasmlaringizdan musiqali video yasang'),
          findsOneWidget,
        );
        expect(find.byTooltip('Orqaga'), findsNothing);
      });

      testWidgets('should open the video when photos are picked', (
        tester,
      ) async {
        // Arrange
        await tester.pumpEditor(fakes);

        // Act
        await tester.pickPhotos(fakes, 3);

        // Assert
        expect(find.text('Yangi video'), findsOneWidget);
        expect(thumbnailPaths(tester), ['p0', 'p1', 'p2']);
        expect(find.byIcon(Icons.play_arrow_rounded), findsNothing);
      });

      testWidgets('should stay home when the picker is closed', (tester) async {
        // Arrange
        await tester.pumpEditor(fakes);

        // Act
        await tester.pickPhotos(fakes, 0);

        // Assert
        expect(find.text('Rasmlarni tanlash'), findsOneWidget);
      });

      testWidgets('should open the video when lost photos come back', (
        tester,
      ) async {
        // Arrange
        fakes.photos.lost = const Result.ok(['a', 'b']);

        // Act
        await tester.pumpEditor(fakes);
        await tester.pumpStage();

        // Assert
        expect(thumbnailPaths(tester), ['a', 'b']);
      });

      testWidgets('should say why when photos cannot be opened', (
        tester,
      ) async {
        // Arrange
        fakes.photos.picked = const Result.error(PhotosUnavailableFailure());
        await tester.pumpEditor(fakes);

        // Act
        await tester.tapAndPump(find.text('Rasmlarni tanlash'));

        // Assert
        expect(
          find.text('Rasmlarni ochib boʻlmadi. Qayta urinib koʻring.'),
          findsOneWidget,
        );
        await tester.pump(const Duration(seconds: 4));
      });
    });

    group('editing', () {
      testWidgets('should not make a video when there is one photo', (
        tester,
      ) async {
        // Arrange
        await tester.pumpEditor(fakes);
        await tester.pickPhotos(fakes, 1);

        // Act
        await tester.tapAndPump(find.text('Kamida 2 ta rasm tanlang'));

        // Assert
        expect(find.text('Kamida 2 ta rasm tanlang'), findsOneWidget);
        expect(fakes.video.projects, isEmpty);
      });

      testWidgets('should say how long the video is when photos are added', (
        tester,
      ) async {
        // Arrange
        await tester.pumpEditor(fakes);

        // Act
        await tester.pickPhotos(fakes, 3);

        // Assert
        expect(find.text('3 / 30 rasm · 9 soniya'), findsOneWidget);
      });

      testWidgets('should change the order when a photo is held and dragged', (
        tester,
      ) async {
        // Arrange
        await tester.pumpEditor(fakes);
        await tester.pickPhotos(fakes, 3);

        // Act
        final finger = await tester.startGesture(
          tester.getCenter(find.byType(PhotoThumbnail).first),
        );
        await tester.pump(PhotoDragListener.hold);
        for (var i = 0; i < 10; i++) {
          await finger.moveBy(const Offset(8, 0));
          await tester.pump(const Duration(milliseconds: 40));
        }
        await finger.up();
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pump(const Duration(milliseconds: 400));

        // Assert
        expect(thumbnailPaths(tester), ['p1', 'p0', 'p2']);
        expect(preview(tester).slideshow.slides.first.path, 'p1');
      });

      testWidgets('should scroll and keep the order when swiped quickly', (
        tester,
      ) async {
        // Arrange
        await tester.pumpEditor(fakes);
        await tester.pickPhotos(fakes, 9);

        // Act
        await tester.drag(
          find.byType(PhotoThumbnail).at(2),
          const Offset(-120, 0),
        );
        await tester.pump();

        // Assert
        expect(preview(tester).slideshow.slides.first.path, 'p0');
        expect(
          tester.getCenter(find.byType(PhotoThumbnail).at(1)).dx,
          lessThan(100),
        );
      });

      testWidgets('should remove the photo when delete is tapped', (
        tester,
      ) async {
        // Arrange
        await tester.pumpEditor(fakes);
        await tester.pickPhotos(fakes, 3);

        // Act
        await tester.tapAndPump(find.bySemanticsLabel('2-rasm'));
        await tester.tapAndPump(find.byTooltip('Rasmni olib tashlash'));

        // Assert
        expect(thumbnailPaths(tester), ['p0', 'p2']);
        expect(find.text('Videoni tayyorlash'), findsOneWidget);
      });

      testWidgets('should survive when the last photo is removed', (
        tester,
      ) async {
        // Arrange
        await tester.pumpEditor(fakes);
        await tester.pickPhotos(fakes, 1);

        // Act
        await tester.tapAndPump(find.bySemanticsLabel('1-rasm'));
        await tester.tapAndPump(find.byTooltip('Rasmni olib tashlash'));

        // Assert
        expect(find.byType(PhotoThumbnail), findsNothing);
        expect(tester.takeException(), isNull);
      });

      testWidgets('should pause the music too when the preview is tapped', (
        tester,
      ) async {
        // Arrange
        await tester.pumpEditor(fakes);
        await tester.pickPhotos(fakes, 2);
        await chooseMusic(tester);
        final heard = fakes.playback.playing;

        // Act
        await tester.tapAndPump(find.byType(PreviewPlayer));

        // Assert
        expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
        expect(heard, isNotNull);
        expect(fakes.playback.playing, isNull);
      });

      testWidgets('should show the next photo when its time comes', (
        tester,
      ) async {
        // Arrange
        await tester.pumpEditor(fakes);
        await tester.pickPhotos(fakes, 2);

        // Act
        await tester.pump(const Duration(seconds: 4));

        // Assert
        expect(preview(tester).moment.index, 1);
      });

      testWidgets('should start again with the music when the video ends', (
        tester,
      ) async {
        // Arrange
        await tester.pumpEditor(fakes);
        await tester.pickPhotos(fakes, 2);
        fakes.playback.seeks.clear();

        // Act
        await tester.pump(const Duration(seconds: 6));
        await tester.pump(const Duration(milliseconds: 500));

        // Assert
        expect(preview(tester).moment.index, 0);
        expect(fakes.playback.seeks, [Duration.zero]);
      });
    });

    group('music', () {
      testWidgets('should offer another try when there is no internet', (
        tester,
      ) async {
        // Arrange
        final online = fakes.onlineMusic.answer;
        fakes.onlineMusic.answer = const Result.error(NoInternetFailure());
        await tester.pumpEditor(fakes);
        await tester.pickPhotos(fakes, 2);
        await tester.tapAndPump(find.text('Musiqa'));
        final before = find.text('Bayram').evaluate().length;
        fakes.onlineMusic.answer = online;

        // Act
        await tester.tapAndPump(find.text('Qayta urinish'));

        // Assert
        expect(before, 0);
        expect(find.text('Bayram'), findsOneWidget);
        expect(find.text('Qayta urinish'), findsNothing);
      });

      testWidgets('should offer the phone only when there is no online music', (
        tester,
      ) async {
        // Arrange
        fakes.onlineMusic.answer = const Result.ok([]);
        await tester.pumpEditor(fakes);
        await tester.pickPhotos(fakes, 2);

        // Act
        await tester.tapAndPump(find.text('Musiqa'));

        // Assert
        expect(find.text('Telefondan musiqa yuklash'), findsOneWidget);
        expect(find.text('Internetdan'), findsNothing);
      });

      testWidgets('should play and keep the track when it is chosen', (
        tester,
      ) async {
        // Arrange
        await tester.pumpEditor(fakes);
        await tester.pickPhotos(fakes, 2);

        // Act
        await tester.tapAndPump(find.text('Musiqa'));
        await tester.tapAndPump(find.text('Bayram'));
        await tester.tapAndPump(find.text('Tayyor'));

        // Assert
        expect(fakes.playback.playing?.name, 'Bayram');
        expect(find.text('Videoni tayyorlash'), findsOneWidget);
      });

      testWidgets('should use the track when it comes from the phone', (
        tester,
      ) async {
        // Arrange
        fakes.music.picked = const Result.ok(
          MusicTrack.fromPhone(name: 'Yor-yor', path: '/yor.mp3'),
        );
        await tester.pumpEditor(fakes);
        await tester.pickPhotos(fakes, 2);

        // Act
        await tester.tapAndPump(find.text('Musiqa'));
        await tester.tapAndPump(find.text('Telefondan musiqa yuklash'));

        // Assert
        expect(find.text('Telefoningizdan'), findsOneWidget);
        expect(fakes.playback.playing?.name, 'Yor-yor');
      });

      testWidgets('should say so when the file cannot be played', (
        tester,
      ) async {
        // Arrange
        fakes.music.picked = const Result.ok(
          MusicTrack.fromPhone(name: 'Buzuq', path: '/broken.mp3'),
        );
        fakes.playback.unplayable.add('/broken.mp3');
        await tester.pumpEditor(fakes);
        await tester.pickPhotos(fakes, 2);

        // Act
        await tester.tapAndPump(find.text('Musiqa'));
        await tester.tapAndPump(find.text('Telefondan musiqa yuklash'));

        // Assert
        expect(
          find.text('Bu faylni ochib boʻlmadi. Boshqa musiqa tanlang.'),
          findsOneWidget,
        );
        expect(find.text('Buzuq'), findsNothing);
        await tester.pump(const Duration(seconds: 4));
      });
    });

    group('animation', () {
      testWidgets('should use the animation when it is chosen', (tester) async {
        // Arrange
        await tester.pumpEditor(fakes);
        await tester.pickPhotos(fakes, 2);

        // Act
        await tester.tapAndPump(find.text('Animatsiya'));
        await tester.tapAndPump(find.text('Soat bongi'));
        await tester.tapAndPump(find.text('Tayyor'));

        // Assert
        final slideshow = preview(tester).slideshow;
        expect(
          {for (var i = 0; i < slideshow.length; i++) slideshow.animationOf(i)},
          {PhotoAnimation.pendulum},
        );
      });
    });

    group('leaving', () {
      testWidgets('should ask and stop the music when back is pressed', (
        tester,
      ) async {
        // Arrange
        await tester.pumpEditor(fakes);
        await tester.pickPhotos(fakes, 2);
        await chooseMusic(tester);
        final heard = fakes.playback.playing;

        // Act
        await tester.tapAndPump(find.byTooltip('Orqaga'));

        // Assert
        expect(find.text('Haqiqatan ham chiqmoqchimisiz?'), findsOneWidget);
        expect(heard, isNotNull);
        expect(fakes.playback.playing, isNull);
      });

      testWidgets('should keep the video when staying', (tester) async {
        // Arrange
        await tester.pumpEditor(fakes);
        await tester.pickPhotos(fakes, 2);
        await tester.tapAndPump(find.byTooltip('Orqaga'));

        // Act
        await tester.tapAndPump(find.text('Qolish'));

        // Assert
        expect(find.byType(PhotoThumbnail), findsNWidgets(2));
        expect(find.byIcon(Icons.play_arrow_rounded), findsNothing);
      });

      testWidgets('should go home when leaving', (tester) async {
        // Arrange
        await tester.pumpEditor(fakes);
        await tester.pickPhotos(fakes, 2);
        await tester.tapAndPump(find.byTooltip('Orqaga'));

        // Act
        await tester.tapAndPump(find.text('Chiqish'));

        // Assert
        expect(find.text('Rasmlarni tanlash'), findsOneWidget);
      });

      testWidgets('should close the sheet first when the phone goes back', (
        tester,
      ) async {
        // Arrange
        await tester.pumpEditor(fakes);
        await tester.pickPhotos(fakes, 2);
        await tester.tapAndPump(find.text('Animatsiya'));

        // Act
        await tester.binding.handlePopRoute();
        await tester.pumpStage();

        // Assert
        expect(find.text('Videoni tayyorlash'), findsOneWidget);
        expect(find.text('Haqiqatan ham chiqmoqchimisiz?'), findsNothing);
      });
    });

    group('making the video', () {
      Future<void> startExport(WidgetTester tester) async {
        await tester.pumpEditor(fakes);
        await tester.pickPhotos(fakes, 2);
        await tester.tapAndPump(find.text('Videoni tayyorlash'));
      }

      testWidgets('should show the progress when the video is made', (
        tester,
      ) async {
        // Arrange
        await startExport(tester);

        // Act
        fakes.video.reportProgress(0.65);
        await tester.pump();

        // Assert
        expect(find.text('Video tayyorlanmoqda'), findsOneWidget);
        expect(find.text('64%'), findsOneWidget);
      });

      testWidgets('should return to editing when it is cancelled', (
        tester,
      ) async {
        // Arrange
        await startExport(tester);

        // Act
        await tester.tapAndPump(find.text('Bekor qilish'));

        // Assert
        expect(find.byType(PhotoThumbnail), findsNWidgets(2));
        expect(fakes.video.isCanceled, isTrue);
      });

      testWidgets('should share the video when it is saved', (tester) async {
        // Arrange
        await startExport(tester);
        fakes.video.finish();
        await tester.pumpStage();

        // Act
        await tester.tapAndPump(find.text('Ulashish'));

        // Assert
        expect(find.text('Galereyaga saqlandi'), findsOneWidget);
        expect(fakes.video.shared, [FakeVideoRepository.path]);
      });

      testWidgets('should start over when a new video is wanted', (
        tester,
      ) async {
        // Arrange
        await startExport(tester);
        fakes.video.finish();
        await tester.pumpStage();

        // Act
        await tester.tapAndPump(find.text('Yangi video'));

        // Assert
        expect(find.text('Rasmlarni tanlash'), findsOneWidget);
      });

      testWidgets('should save on a new try when there was no room', (
        tester,
      ) async {
        // Arrange
        fakes.video.saveResult = const Result.error(StorageFullFailure());
        await startExport(tester);
        fakes.video.finish();
        await tester.pumpStage();
        final sawFailure = find
            .textContaining('Telefon xotirasida joy yetmadi')
            .evaluate()
            .isNotEmpty;
        fakes.video.saveResult = const Result.ok(null);

        // Act
        await tester.tapAndPump(find.text('Qayta urinish'));

        // Assert
        expect(sawFailure, isTrue);
        expect(find.text('Galereyaga saqlandi'), findsOneWidget);
      });
    });

    testWidgets('should fit when the phone is small and the text large', (
      tester,
    ) async {
      // Arrange
      await tester.pumpEditor(fakes);
      tester.view.physicalSize = const Size(320, 568);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      // Act
      await tester.pickPhotos(fakes, 3);
      await tester.tapAndPump(find.text('Animatsiya'));
      await tester.tapAndPump(find.text('Tayyor'));
      await tester.tapAndPump(find.text('Videoni tayyorlash'));
      fakes.video.finish(const Result.error(GalleryPermissionFailure()));
      await tester.pumpStage();

      // Assert
      expect(tester.takeException(), isNull);
      expect(find.text('Qayta urinish'), findsOneWidget);
    });

    testWidgets('should wait for a tap when less motion is wanted', (
      tester,
    ) async {
      // Arrange
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpEditor(fakes);

      // Act
      await tester.pickPhotos(fakes, 2);

      // Assert
      expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
      expect(fakes.playback.playing, isNull);
    });
  });
}
