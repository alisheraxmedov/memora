import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

/// Lifts a photo of the strip after a short hold, sooner than Flutter does by
/// itself. A quick swipe still scrolls the strip.
class PhotoDragListener extends ReorderableDragStartListener {
  const PhotoDragListener({
    super.key,
    required super.index,
    required super.child,
  });

  static const Duration hold = Duration(milliseconds: 220);

  @override
  MultiDragGestureRecognizer createRecognizer() =>
      DelayedMultiDragGestureRecognizer(debugOwner: this, delay: hold);
}
