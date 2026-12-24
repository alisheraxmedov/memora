import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/overlay_font.dart';
import '../../domain/entities/photo_overlay.dart';
import 'overlays_state.dart';
import 'photos_view_model.dart';

final overlaysViewModelProvider =
    NotifierProvider<OverlaysViewModel, OverlaysState>(OverlaysViewModel.new);

/// Puts texts and icons on the selected photo and changes them.
class OverlaysViewModel extends Notifier<OverlaysState> {
  int _nextId = 0;

  int? get _photoId => ref.read(photosViewModelProvider).selectedId;

  @override
  OverlaysState build() => const OverlaysState();

  /// The text or icon being changed, if any.
  PhotoOverlay? get selected {
    for (final overlay in state.on(_photoId)) {
      if (overlay.id == state.selectedId) return overlay;
    }
    return null;
  }

  void addText(String text) =>
      _add(PhotoOverlay.text(id: _nextId++, content: text));

  void addIcon(String icon) =>
      _add(PhotoOverlay.icon(id: _nextId++, content: icon));

  void select(int? id) =>
      state = OverlaysState(byPhoto: state.byPhoto, selectedId: id);

  void setText(String text) => _restyle(content: text);

  void setFont(OverlayFont font) => _restyle(font: font);

  void setColor(int color) => _restyle(color: color);

  /// Puts [overlay] in the place of the one with the same id.
  void replace(PhotoOverlay overlay) => _save([
    for (final other in state.on(_photoId))
      other.id == overlay.id ? overlay : other,
  ]);

  void removeSelected() {
    _save([
      for (final overlay in state.on(_photoId))
        if (overlay.id != state.selectedId) overlay,
    ]);
    select(null);
  }

  void _restyle({String? content, OverlayFont? font, int? color}) {
    final overlay = selected;
    if (overlay == null) return;
    replace(overlay.restyled(content: content, font: font, color: color));
  }

  void _add(PhotoOverlay overlay) {
    if (_photoId == null) return;
    _save([...state.on(_photoId), overlay]);
    select(overlay.id);
  }

  void _save(List<PhotoOverlay> overlays) {
    final photoId = _photoId;
    if (photoId == null) return;
    state = OverlaysState(
      byPhoto: {...state.byPhoto, photoId: overlays},
      selectedId: state.selectedId,
    );
  }
}
