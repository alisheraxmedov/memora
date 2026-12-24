import '../../domain/entities/photo_overlay.dart';

/// The texts and icons on every photo.
class OverlaysState {
  const OverlaysState({this.byPhoto = const {}, this.selectedId});

  /// By the id of the photo, the topmost last.
  final Map<int, List<PhotoOverlay>> byPhoto;

  /// The text or icon being changed, if any.
  final int? selectedId;

  List<PhotoOverlay> on(int? photoId) => byPhoto[photoId] ?? const [];
}
