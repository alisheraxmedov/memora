import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show RawImage;
import 'package:memora/app/memora_app.dart';
import 'package:memora/core/errors/result.dart';
import 'package:memora/features/editor/domain/entities/photo_position.dart';
import 'package:memora/features/editor/domain/entities/slide.dart';
import 'package:memora/features/editor/presentation/viewmodels/playback_view_model.dart';
import 'package:memora/features/editor/presentation/viewmodels/slideshow_provider.dart';
import 'package:memora/features/editor/presentation/widgets/decor_picture.dart';
import 'package:memora/features/editor/presentation/widgets/framed_photo.dart';
import 'package:memora/features/editor/presentation/widgets/photo_mover.dart';
import 'package:memora/features/editor/presentation/widgets/preview_player.dart';

import '../../../../helpers/editor_fakes.dart';
import '../../../../helpers/pump_editor.dart';

void main() {
  group('PhotoMover', () {
    late EditorFakes fakes;
    late Directory folder;

    setUp(() {
      fakes = EditorFakes();
      folder = Directory.systemTemp.createTempSync('mover');
    });
    tearDown(() => folder.deleteSync(recursive: true));

    ProviderContainer containerOf(WidgetTester tester) =>
        ProviderScope.containerOf(tester.element(find.byType(MemoraApp)));

    List<Slide> slidesOf(WidgetTester tester) =>
        containerOf(tester).read(slideshowProvider).slides;

    /// Opens the editor with two photos that are twice as wide as tall.
    Future<void> openWithWidePhotos(WidgetTester tester) async {
      await tester.pumpEditor(fakes);
      final path = '${folder.path}/wide.png';
      await tester.runAsync(() async {
        final recorder = ui.PictureRecorder();
        ui.Canvas(recorder)
            .drawColor(const ui.Color(0xFFFF0000), ui.BlendMode.src);
        final image = await recorder.endRecording().toImage(80, 40);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        File(path).writeAsBytesSync(data!.buffer.asUint8List());
      });
      fakes.photos.picked = Result.ok([path, path]);
      await tester.tapAndPump(find.text('Rasmlarni tanlash'));
      // Reading and decoding a photo takes a few turns of the real clock.
      bool isDecoded() => tester
          .widgetList<RawImage>(
            find.descendant(
              of: find.byType(PreviewPlayer),
              matching: find.byType(RawImage),
            ),
          )
          .any((it) => it.image != null);
      for (var i = 0; i < 100 && !isDecoded(); i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump();
      }
    }

    testWidgets('should move only the photo in the preview when it is dragged '
        'in its frame', (tester) async {
      // Arrange
      await openWithWidePhotos(tester);
      await tester.tapAndPump(find.text('Ramka'));
      await tester.tapAndPump(find.text('Yurakchalar'));

      // Act
      await tester.drag(find.byType(PhotoMover), const Offset(60, 0));
      await tester.pumpStage();

      // Assert
      final [first, second] = slidesOf(tester);
      expect(first.position.x, lessThan(0));
      expect(first.position.y, 0);
      expect(second.position, const PhotoPosition());
    });

    testWidgets('should stop the preview when the photo is dragged', (
      tester,
    ) async {
      // Arrange
      await openWithWidePhotos(tester);
      await tester.tapAndPump(find.text('Ramka'));

      // Act
      await tester.drag(find.byType(PhotoMover), const Offset(60, 0));
      await tester.pumpStage();

      // Assert
      final playback = containerOf(tester).read(playbackViewModelProvider);
      expect(playback.isPlaying, isFalse);
    });

    testWidgets('should still play and pause when the photo is tapped', (
      tester,
    ) async {
      // Arrange
      await openWithWidePhotos(tester);
      await tester.tapAndPump(find.text('Ramka'));

      // Act
      await tester.tapAndPump(find.byType(PreviewPlayer));

      // Assert
      final playback = containerOf(tester).read(playbackViewModelProvider);
      expect(playback.isPlaying, isFalse);
    });

    testWidgets('should keep the frame and the place when texts are added', (
      tester,
    ) async {
      // Arrange
      await openWithWidePhotos(tester);
      await tester.tapAndPump(find.text('Ramka'));
      await tester.tapAndPump(find.text('Yurakchalar'));
      await tester.drag(find.byType(PhotoMover), const Offset(-60, 0));
      await tester.pumpStage();
      await tester.tapAndPump(find.text('Tayyor'));

      // Act
      await tester.tapAndPump(find.text('Matn'));

      // Assert
      final shown = tester.widget<FramedPhoto>(
        find.descendant(
          of: find.byType(DecorPicture),
          matching: find.byType(FramedPhoto),
        ),
      );
      expect(shown.slide.frame, slidesOf(tester).first.frame);
      expect(shown.slide.position.x, greaterThan(0));
    });
  });
}
