import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart' show TextAlign, TextPainter, TextSpan;

import '../../../../core/theme/overlay_text_style.dart';
import '../../domain/entities/overlay_layout.dart';
import '../../domain/entities/photo_overlay.dart';
import '../../domain/entities/polaroid_layout.dart';
import '../../domain/entities/slide.dart';
import '../../drawing/frames/frame_art.dart';
import '../../drawing/pendulum_art.dart';

/// Draws the still pictures the encoder turns into a video.
class FrameComposer {
  const FrameComposer(this.frame);

  /// So few pixels that the photo looks out of focus when it is large.
  static const ui.Size _backdrop = ui.Size(1, 20);

  static const double _thumbnailScale = 0.3;

  /// The pendulum is twice as tall as the video, more than some phones can
  /// hold in one picture, so it is drawn smaller and stretched.
  static const double _pendulumScale = 0.75;

  /// Size of the video in pixels.
  final ui.Size frame;

  ui.Size get cardSize => ui.Size(
    frame.width * (1 - 2 * PolaroidLayout.left),
    frame.height * (1 - 2 * PolaroidLayout.top),
  );

  /// Room around a card in its own picture, for the shadow.
  double get cardMargin => (frame.width * 0.06).roundToDouble();

  /// Where the top left corner of a card's picture goes in the video.
  ui.Offset get cardOffset => ui.Offset(
    frame.width * PolaroidLayout.left - cardMargin,
    frame.height * PolaroidLayout.top - cardMargin,
  );

  ui.Size get cardPictureSize => ui.Size(
    cardSize.width + 2 * cardMargin,
    cardSize.height + 2 * cardMargin,
  );

  ui.Size get pendulumSize => PendulumArt.sizeFor(frame);

  /// The photo filling the whole frame.
  Future<void> writePhoto(Slide slide, String outputPath) =>
      _writeCover(slide, frame, outputPath);

  /// The same as [writePhoto], small enough for a list of videos.
  Future<void> writeThumbnail(Slide slide, String outputPath) =>
      _writeCover(slide, frame * _thumbnailScale, outputPath);

  /// The table with the last of [cards] on top. [index] is the number of that
  /// card in the video. Only two cards are needed: cards further down lean the
  /// same way as one of these, so they are hidden.
  Future<void> writePile(
    List<Slide> cards,
    int index,
    String outputPath,
  ) async {
    final photos = <_Photo>[];
    try {
      for (final card in cards) {
        photos.add(await _load(card, cardSize));
      }
      await _write(outputPath, frame, (canvas) {
        _drawTable(canvas);
        for (var i = 0; i < cards.length; i++) {
          canvas
            ..save()
            ..translate(frame.width / 2, frame.height / 2)
            ..rotate(PolaroidLayout.tilt(index - cards.length + 1 + i))
            ..translate(-cardSize.width / 2, -cardSize.height / 2);
          _drawCard(canvas, photos[i], cards[i]);
          canvas.restore();
        }
      });
    } finally {
      for (final photo in photos) {
        photo.dispose();
      }
    }
  }

  /// The table before the first card falls on it.
  Future<void> writeTable(String outputPath) =>
      _write(outputPath, frame, _drawTable);

  /// The pendulum on a transparent background, with its pivot in the middle.
  Future<void> writePendulum(String outputPath) =>
      _write(outputPath, pendulumSize * _pendulumScale, (canvas) {
        canvas.scale(_pendulumScale);
        PendulumArt.paint(canvas, frame);
      });

  /// One card on a transparent background, for the falling layer.
  Future<void> writeCard(Slide slide, String outputPath) async {
    final photo = await _load(slide, cardSize);
    try {
      await _write(outputPath, cardPictureSize, (canvas) {
        canvas.translate(cardMargin, cardMargin);
        _drawCard(canvas, photo, slide);
      });
    } finally {
      photo.dispose();
    }
  }

  static Future<void> _writeCover(
    Slide slide,
    ui.Size size,
    String outputPath,
  ) async {
    final photo = await _load(slide, size);
    try {
      await _write(
        outputPath,
        size,
        (canvas) => _drawSlide(canvas, photo, slide, ui.Offset.zero & size),
      );
    } finally {
      photo.dispose();
    }
  }

  static void _drawTable(ui.Canvas canvas) => canvas.drawColor(
    const ui.Color(PolaroidLayout.tableColor),
    ui.BlendMode.src,
  );

  void _drawCard(ui.Canvas canvas, _Photo photo, Slide slide) {
    final card = ui.Offset.zero & cardSize;
    final border = cardSize.width * PolaroidLayout.border;
    canvas
      ..drawRect(
        card.translate(0, frame.width * 0.008),
        ui.Paint()
          ..color = const ui.Color(0x59000000)
          ..maskFilter = ui.MaskFilter.blur(
            ui.BlurStyle.normal,
            frame.width * 0.015,
          ),
      )
      ..drawRect(card, ui.Paint()..color = const ui.Color(0xFFFFFFFF));
    final window = ui.Rect.fromLTRB(
      border,
      border,
      cardSize.width - border,
      cardSize.height - cardSize.width * PolaroidLayout.bottomBorder,
    );
    _drawSlide(canvas, photo, slide, window);
  }

  /// The photo with its colours, its frame and its texts and icons.
  static void _drawSlide(
    ui.Canvas canvas,
    _Photo photo,
    Slide slide,
    ui.Rect target,
  ) {
    final paint = ui.Paint()..filterQuality = ui.FilterQuality.medium;
    if (!slide.look.isPlain) {
      paint.colorFilter = ui.ColorFilter.matrix(slide.look.matrix.values);
    }
    final art = FrameArt.of(slide.frame, slide.caption);
    if (art == null) {
      _drawCover(canvas, photo.image, target, paint);
    } else {
      final window = art.window(target.size);
      canvas
        ..save()
        ..translate(target.left, target.top)
        ..clipRect(ui.Offset.zero & target.size);
      if (photo.backdrop case final backdrop?) {
        _drawCover(
          canvas,
          backdrop,
          ui.Offset.zero & target.size,
          ui.Paint()
            ..filterQuality = ui.FilterQuality.high
            ..colorFilter = paint.colorFilter,
        );
      }
      canvas
        ..save()
        ..clipRRect(window);
      _drawCover(canvas, photo.image, window.outerRect, paint);
      canvas.restore();
      art.paint(canvas, target.size);
      canvas.restore();
    }
    _drawOverlays(canvas, slide.overlays, target);
  }

  static void _drawOverlays(
    ui.Canvas canvas,
    List<PhotoOverlay> overlays,
    ui.Rect target,
  ) {
    if (overlays.isEmpty) return;
    canvas
      ..save()
      ..clipRect(target);
    for (final overlay in overlays) {
      final painter = TextPainter(
        text: TextSpan(
          text: overlay.content,
          style: overlayTextStyle(
            size: target.width * overlay.sizeRatio,
            color: ui.Color(overlay.color),
            family: overlay.family,
            weight: overlay.weight,
          ),
        ),
        textAlign: TextAlign.center,
        textDirection: ui.TextDirection.ltr,
      )..layout(maxWidth: target.width * OverlayLayout.maxWidth);
      canvas
        ..save()
        ..translate(
          target.left + target.width * overlay.x,
          target.top + target.height * overlay.y,
        )
        ..rotate(overlay.rotation)
        ..scale(overlay.scale);
      painter
        ..paint(canvas, ui.Offset(-painter.width / 2, -painter.height / 2))
        ..dispose();
      canvas.restore();
    }
    canvas.restore();
  }

  static void _drawCover(
    ui.Canvas canvas,
    ui.Image photo,
    ui.Rect target,
    ui.Paint paint,
  ) {
    final scale = math.max(
      target.width / photo.width,
      target.height / photo.height,
    );
    final source = ui.Rect.fromCenter(
      center: ui.Offset(photo.width / 2, photo.height / 2),
      width: target.width / scale,
      height: target.height / scale,
    );
    canvas.drawImageRect(photo, source, target, paint);
  }

  static Future<_Photo> _load(Slide slide, ui.Size target) async {
    final image = await _decode(slide.path, target);
    final hasBackdrop =
        FrameArt.of(slide.frame, slide.caption)?.hasBackdrop ?? false;
    try {
      return _Photo(
        image,
        hasBackdrop ? await _decode(slide.path, _backdrop) : null,
      );
    } on Object {
      image.dispose();
      rethrow;
    }
  }

  /// Decodes a photo no larger than it takes to cover [target].
  static Future<ui.Image> _decode(String path, ui.Size target) async {
    final buffer = await ui.ImmutableBuffer.fromFilePath(path);
    final codec = await ui.instantiateImageCodecWithSize(
      buffer,
      getTargetSize: (width, height) {
        final scale = math.max(target.width / width, target.height / height);
        return ui.TargetImageSize(
          width: scale < 1 ? (width * scale).ceil() : null,
        );
      },
    );
    try {
      return (await codec.getNextFrame()).image;
    } finally {
      codec.dispose();
    }
  }

  static Future<void> _write(
    String path,
    ui.Size size,
    void Function(ui.Canvas canvas) draw,
  ) async {
    final recorder = ui.PictureRecorder();
    draw(ui.Canvas(recorder));
    final picture = recorder.endRecording();
    ui.Image? image;
    try {
      image = await picture.toImage(size.width.round(), size.height.round());
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) throw const FormatException('Picture not encoded');
      await File(path).writeAsBytes(data.buffer.asUint8List());
    } finally {
      image?.dispose();
      picture.dispose();
    }
  }
}

/// A decoded photo, and a tiny copy of it when its frame needs one.
class _Photo {
  const _Photo(this.image, this.backdrop);

  final ui.Image image;
  final ui.Image? backdrop;

  void dispose() {
    image.dispose();
    backdrop?.dispose();
  }
}
