import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:memora/features/editor/data/services/frame_composer.dart';
import 'package:memora/features/editor/domain/entities/photo_filter.dart';
import 'package:memora/features/editor/domain/entities/photo_frame.dart';
import 'package:memora/features/editor/domain/entities/photo_look.dart';
import 'package:memora/features/editor/domain/entities/photo_overlay.dart';
import 'package:memora/features/editor/domain/entities/photo_position.dart';
import 'package:memora/features/editor/domain/entities/player_caption.dart';
import 'package:memora/features/editor/domain/entities/polaroid_layout.dart';
import 'package:memora/features/editor/domain/entities/slide.dart';
import 'package:memora/features/editor/drawing/frames/frame_art.dart';

void main() {
  group('FrameComposer', () {
    const composer = FrameComposer(ui.Size(90, 160));
    const red = ui.Color(0xFFFF0000);
    const blue = ui.Color(0xFF0000FF);
    late Directory folder;

    setUp(() => folder = Directory.systemTemp.createTempSync('composer'));
    tearDown(() => folder.deleteSync(recursive: true));

    /// A wide photo: [red] with a [blue] strip at each side.
    Future<String> writeWidePhoto() async {
      final recorder = ui.PictureRecorder();
      ui.Canvas(recorder)
        ..drawColor(blue, ui.BlendMode.src)
        ..drawRect(
          const ui.Rect.fromLTRB(100, 0, 300, 200),
          ui.Paint()..color = red,
        );
      final image = await recorder.endRecording().toImage(400, 200);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      final file = File('${folder.path}/photo.png');
      await file.writeAsBytes(data!.buffer.asUint8List());
      return file.path;
    }

    Future<ui.Image> read(String path) async {
      final codec = await ui.instantiateImageCodec(
        await File(path).readAsBytes(),
      );
      return (await codec.getNextFrame()).image;
    }

    Future<ui.Color> colorAt(ui.Image image, int x, int y) async {
      final data = await image.toByteData();
      final offset = (y * image.width + x) * 4;
      return ui.Color.fromARGB(
        data!.getUint8(offset + 3),
        data.getUint8(offset),
        data.getUint8(offset + 1),
        data.getUint8(offset + 2),
      );
    }

    testWidgets('should fill the frame when the photo has another shape', (
      tester,
    ) async {
      await tester.runAsync(() async {
        // Arrange
        final photo = await writeWidePhoto();
        final output = '${folder.path}/out.png';

        // Act
        await composer.writePhoto(Slide(path: photo), output);

        // Assert
        final image = await read(output);
        expect((image.width, image.height), (90, 160));
        expect(await colorAt(image, 1, 1), red);
        expect(await colorAt(image, 88, 158), red);
      });
    });

    testWidgets('should change the colours when the photo has a filter', (
      tester,
    ) async {
      await tester.runAsync(() async {
        // Arrange
        final photo = await writeWidePhoto();
        final output = '${folder.path}/out.png';

        // Act
        await composer.writePhoto(
          Slide(
            path: photo,
            look: const PhotoLook(filter: PhotoFilter.mono),
          ),
          output,
        );

        // Assert
        final color = await colorAt(await read(output), 45, 80);
        expect(color.r, closeTo(color.g, 0.01));
        expect(color.g, closeTo(color.b, 0.01));
      });
    });

    for (final frame in PhotoFrame.values.skip(1)) {
      testWidgets('should show the photo inside the frame when using $frame', (
        tester,
      ) async {
        await tester.runAsync(() async {
          // Arrange
          final photo = await writeWidePhoto();
          final output = '${folder.path}/out.png';

          // Act
          await composer.writePhoto(Slide(path: photo, frame: frame), output);

          // Assert
          final image = await read(output);
          expect(await colorAt(image, 45, 60), red);
          expect(await colorAt(image, 1, 80), isNot(red));
        });
      });
    }

    for (final frame in PhotoFrame.values.skip(1)) {
      testWidgets('should cover nothing of the photo when using $frame', (
        tester,
      ) async {
        await tester.runAsync(() async {
          // Arrange
          const size = ui.Size(270, 480);
          final photo = await writeWidePhoto();
          final output = '${folder.path}/out.png';
          // Without the soft shadow along the edge.
          final seen = FrameArt.of(
            frame,
            const PlayerCaption(),
          )!.window(size).outerRect.deflate(14);

          // Act
          await const FrameComposer(size)
              .writePhoto(Slide(path: photo, frame: frame), output);

          // Assert
          final image = await read(output);
          final data = await image.toByteData();
          final covered = [
            for (var y = seen.top.ceil(); y < seen.bottom.floor(); y++)
              for (var x = seen.left.ceil(); x < seen.right.floor(); x++)
                if (data!.getUint8((y * image.width + x) * 4) < 250) (x, y),
          ];
          expect(covered, isEmpty);
        });
      });
    }

    testWidgets('should show the photo behind the film when it has holes', (
      tester,
    ) async {
      await tester.runAsync(() async {
        // Arrange
        final photo = await writeWidePhoto();
        final output = '${folder.path}/out.png';

        // Act
        await composer.writePhoto(
          Slide(path: photo, frame: PhotoFrame.film),
          output,
        );

        // Assert
        final hole = await colorAt(await read(output), 5, 4);
        expect(hole.r, greaterThan(hole.g + 0.2));
      });
    });

    testWidgets('should show the edge of the photo when it was moved there', (
      tester,
    ) async {
      await tester.runAsync(() async {
        // Arrange
        final photo = await writeWidePhoto();
        final output = '${folder.path}/out.png';

        // Act
        await composer.writePhoto(
          Slide(path: photo, position: const PhotoPosition(x: 1)),
          output,
        );

        // Assert
        final image = await read(output);
        expect(await colorAt(image, 88, 80), blue);
        expect(await colorAt(image, 2, 80), red);
      });
    });

    testWidgets('should show the card on the table when making a pile', (
      tester,
    ) async {
      await tester.runAsync(() async {
        // Arrange
        final photo = await writeWidePhoto();
        final output = '${folder.path}/out.png';

        // Act
        await composer.writePile(
          [Slide(path: photo), Slide(path: photo)],
          1,
          output,
        );

        // Assert
        final image = await read(output);
        expect(
          await colorAt(image, 0, 0),
          const ui.Color(PolaroidLayout.tableColor),
        );
        expect(await colorAt(image, 45, 70), red);
      });
    });

    testWidgets('should draw the text over the photo when it has one', (
      tester,
    ) async {
      await tester.runAsync(() async {
        // Arrange
        final photo = await writeWidePhoto();
        final output = '${folder.path}/out.png';
        // Letters of the test font are solid squares.
        const text = PhotoOverlay.text(
          id: 0,
          content: 'A',
          color: 0xFF0000FF,
          y: 0.25,
          scale: 3,
        );

        // Act
        await composer.writePhoto(
          Slide(path: photo, overlays: const [text]),
          output,
        );

        // Assert
        final image = await read(output);
        expect(await colorAt(image, 45, 40), blue);
        expect(await colorAt(image, 45, 120), red);
      });
    });

    testWidgets('should keep the corners clear when drawing a falling card', (
      tester,
    ) async {
      await tester.runAsync(() async {
        // Arrange
        final photo = await writeWidePhoto();
        final output = '${folder.path}/out.png';

        // Act
        await composer.writeCard(Slide(path: photo), output);

        // Assert
        final image = await read(output);
        expect((await colorAt(image, 0, 0)).a, 0);
        expect(await colorAt(image, image.width ~/ 2, 40), red);
      });
    });
  });
}
