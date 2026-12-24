import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/photo_overlay.dart';
import '../viewmodels/overlays_view_model.dart';
import '../viewmodels/photos_view_model.dart';
import 'overlay_frame.dart';
import 'overlay_grip.dart';
import 'overlay_handle.dart';
import 'overlay_handles.dart';
import 'overlay_prompts.dart';

/// Follows the fingers that move, resize and turn the texts and icons. It is
/// larger than the photo, because two fingers around a small text or a corner
/// of a large one are often outside of it.
class DecorCanvas extends ConsumerStatefulWidget {
  const DecorCanvas({super.key, required this.photo});

  /// Where the photo is on this canvas.
  final Rect photo;

  @override
  ConsumerState<DecorCanvas> createState() => _DecorCanvasState();
}

class _DecorCanvasState extends ConsumerState<DecorCanvas> {
  /// A finger that moves less than this only taps.
  static const double _tapSlop = 6;

  /// Where the fingers on the canvas are, by pointer.
  final Map<int, Offset> _fingers = {};

  Offset _down = Offset.zero;
  bool _isTap = false;
  OverlayHandle? _handle;

  /// Whether the first finger landed on a text or an icon.
  bool _isOnOverlay = false;
  OverlayGrip? _grip;

  OverlaysViewModel get _viewModel =>
      ref.read(overlaysViewModelProvider.notifier);

  List<PhotoOverlay> get _overlays => ref
      .read(overlaysViewModelProvider)
      .on(ref.read(photosViewModelProvider).selectedId);

  OverlayFrame _frameOf(PhotoOverlay overlay) =>
      OverlayFrame(overlay, widget.photo);

  void _onDown(PointerDownEvent event) {
    if (_fingers.length == 2) return;
    _fingers[event.pointer] = event.localPosition;
    if (_fingers.length == 1) {
      _down = event.localPosition;
      _isTap = true;
      _handle = _handleAt(_down);
      final touched = _handle == null ? _overlayAt(_down) : null;
      _isOnOverlay = touched != null;
      if (touched != null) _viewModel.select(touched.id);
    } else {
      _isTap = false;
      _handle = null;
      if (_viewModel.selected == null) _selectNearest();
    }
    _takeHold();
  }

  void _onMove(PointerMoveEvent event) {
    if (!_fingers.containsKey(event.pointer)) return;
    _fingers[event.pointer] = event.localPosition;
    if (_isTap) {
      if ((event.localPosition - _down).distance < _tapSlop) return;
      _isTap = false;
      _takeHold();
      return;
    }
    final grip = _grip;
    final selected = _viewModel.selected;
    if (grip == null || selected == null) return;
    final fingers = _fingers.values.toList();
    if (fingers.length == 2) {
      final [first, second] = fingers;
      _viewModel.replace(grip.moveTo((first + second) / 2, second - first));
    } else if (_handle == OverlayHandle.resize) {
      final center = _frameOf(selected).center;
      _viewModel.replace(grip.moveTo(center, fingers.single - center));
    } else {
      _viewModel.replace(grip.moveTo(fingers.single));
    }
  }

  void _onUp(PointerUpEvent event) {
    if (_fingers.remove(event.pointer) == null) return;
    if (_fingers.isNotEmpty) {
      // The other finger goes on from where it is.
      _isOnOverlay = true;
      _takeHold();
      return;
    }
    _grip = null;
    if (_isTap) _onTap();
  }

  void _onCancel(PointerCancelEvent event) {
    _fingers.clear();
    _grip = null;
  }

  void _onTap() {
    switch (_handle) {
      case OverlayHandle.delete:
        _viewModel.removeSelected();
      case OverlayHandle.edit:
        _edit();
      case OverlayHandle.resize:
        break;
      case null:
        if (!_isOnOverlay) _viewModel.select(null);
    }
  }

  void _edit() {
    final selected = _viewModel.selected;
    if (selected != null) askForOtherText(context, ref, selected);
  }

  /// Remembers where the text and the fingers are now, so that it moves from
  /// here without a jump.
  void _takeHold() {
    _grip = null;
    final selected = _viewModel.selected;
    if (selected == null) return;
    final photo = widget.photo.size;
    final fingers = _fingers.values.toList();
    if (fingers.length == 2) {
      final [first, second] = fingers;
      _grip = OverlayGrip.pinch(selected, first, second, photo);
    } else if (_handle == OverlayHandle.resize) {
      final center = _frameOf(selected).center;
      _grip = OverlayGrip.corner(selected, center, fingers.single, photo);
    } else if (_isOnOverlay) {
      _grip = OverlayGrip.finger(selected, fingers.single, photo);
    }
  }

  OverlayHandle? _handleAt(Offset point) {
    final selected = _viewModel.selected;
    if (selected == null) return null;
    final places = OverlayHandles.places(
      _frameOf(selected),
      context.size!,
      canEdit: !selected.isIcon,
    );
    for (final MapEntry(key: handle, value: place) in places.entries) {
      if ((place - point).distance <= OverlayHandles.touchRadius) return handle;
    }
    return null;
  }

  /// The selected one comes first, then the topmost.
  PhotoOverlay? _overlayAt(Offset point) {
    for (final overlay in [?_viewModel.selected, ..._overlays.reversed]) {
      if (_frameOf(overlay).contains(point)) return overlay;
    }
    return null;
  }

  /// Two fingers around a text mean that text, even when none is selected.
  void _selectNearest() {
    final middle = _fingers.values.reduce((a, b) => a + b) / 2;
    PhotoOverlay? nearest;
    var shortest = double.infinity;
    for (final overlay in _overlays) {
      final distance = (_frameOf(overlay).center - middle).distance;
      if (distance < shortest) {
        shortest = distance;
        nearest = overlay;
      }
    }
    if (nearest != null) _viewModel.select(nearest.id);
  }

  @override
  Widget build(BuildContext context) {
    ref
      ..watch(overlaysViewModelProvider)
      ..watch(photosViewModelProvider);
    final selected = _viewModel.selected;
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: _onDown,
      onPointerMove: _onMove,
      onPointerUp: _onUp,
      onPointerCancel: _onCancel,
      child: selected == null
          ? const SizedBox.expand()
          : OverlayHandles(
              frame: _frameOf(selected),
              onDelete: _viewModel.removeSelected,
              onEdit: selected.isIcon ? null : _edit,
            ),
    );
  }
}
