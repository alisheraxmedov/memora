import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../viewmodels/editor_stage.dart';
import 'editor_top_bar.dart';

/// Where the parts of the page go at each stage, on any screen size.
class EditorLayout {
  EditorLayout({
    required this._stage,
    required this._screen,
    required this._safeArea,
  });

  /// The width of the line around the photo while a video is being made.
  static const double ringWidth = 10;

  static const double _margin = 20;
  static const double _gap = 8;
  static const double _aspectRatio = 9 / 16;
  static const double _previewRadius = 24;

  /// Without the space under them, see [bottomInset].
  static const double _editHeight = 314;
  static const double _doneHeight = 166;
  static const double _decorHeight = 246;
  static const double _looksHeight = 312;

  /// A sheet takes no more than this part of the screen.
  static const double _maxSheetPart = 0.54;

  static const double _maxRing = 236;

  /// The part of the ring that is empty between the line and the photo.
  static const double _ringSpace = 20;

  final EditorStage _stage;
  final Size _screen;
  final EdgeInsets _safeArea;

  double get topBarTop => math.max(_safeArea.top, 24);

  /// The space under the last button.
  double get bottomInset {
    final inset = _safeArea.bottom;
    // The phone's own buttons need a little air above them.
    return inset > 40 ? inset + 8 : math.max(24, inset);
  }

  double get _contentTop => topBarTop + EditorTopBar.height + _gap;

  double get _contentHeight => _screen.height - _contentTop;

  /// Whether the photo is inside the [ring] now.
  bool get hasRing =>
      _stage == EditorStage.exporting || _stage == EditorStage.failed;

  /// The controls lie at the bottom of the page over its whole width.
  double get controlsHeight => switch (_stage) {
    EditorStage.home => _contentHeight,
    EditorStage.edit => _editHeight + bottomInset,
    EditorStage.music ||
    EditorStage.animation => math.min(456, _screen.height * _maxSheetPart),
    EditorStage.filter || EditorStage.frame => _looksHeight + bottomInset,
    EditorStage.decor => _decorHeight + bottomInset,
    EditorStage.exporting ||
    EditorStage.failed => _screen.height - ring.bottom - 3 * _gap,
    EditorStage.done => _doneHeight + bottomInset,
  };

  /// The progress ring that surrounds the photo while a video is being made.
  Rect get ring {
    final side = math.min(_maxRing, _screen.height * 0.28);
    return Rect.fromCenter(
      center: Offset(_screen.width / 2, _screen.height * 0.36),
      width: side,
      height: side,
    );
  }

  /// The preview; it becomes the round photo inside the [ring].
  Rect get preview {
    if (hasRing) return ring.deflate(_ringSpace);
    final bottom = _screen.height - controlsHeight - 2 * _gap;
    final room = Size(
      _screen.width - 2 * _margin,
      math.max(0, bottom - _contentTop),
    );
    final height = math.min(room.height, room.width / _aspectRatio);
    return Rect.fromCenter(
      center: Offset(_screen.width / 2, _contentTop + room.height / 2),
      width: height * _aspectRatio,
      height: height,
    );
  }

  /// Where fingers can hold the texts and icons of a photo: the photo and the
  /// free room around it.
  Rect get canvas => Rect.fromLTRB(
    0,
    _contentTop - _gap,
    _screen.width,
    _screen.height - controlsHeight,
  );

  double get previewRadius => hasRing ? preview.width / 2 : _previewRadius;
}
