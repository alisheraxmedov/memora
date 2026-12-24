import 'dart:math' as math;

import '../../domain/entities/photo_animation.dart';
import '../../domain/entities/slideshow.dart';
import 'export_workspace.dart';
import 'frame_composer.dart';

/// Draws the pictures one video needs into its [ExportWorkspace].
interface class PictureService {
  const PictureService(this._composer);

  final FrameComposer _composer;

  /// Draws the pictures for the photo at [index].
  Future<void> draw(
    Slideshow slideshow,
    int index,
    ExportWorkspace workspace,
  ) async {
    final slides = slideshow.slides;
    if (index == 0) {
      await _composer.writeThumbnail(slides.first, workspace.thumbnail);
      if (slideshow.has(PhotoAnimation.pendulum)) {
        await _composer.writePendulum(workspace.pendulum);
      }
    }
    if (!slideshow.isPolaroid(index)) {
      await _composer.writePhoto(slides[index], workspace.picture(index));
      return;
    }
    final first = slideshow.shotOf(index).first;
    final lowest = math.max(first, index - 1);
    await _composer.writePile(
      slides.sublist(lowest, index + 1),
      index,
      workspace.picture(index),
    );
    // The first card is already on the table when the video starts.
    if (index == 0) return;
    await _composer.writeCard(slides[index], workspace.card(index));
    if (index == first) await _composer.writeTable(workspace.table);
  }
}
