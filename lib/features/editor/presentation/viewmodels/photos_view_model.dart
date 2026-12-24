import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/errors/result.dart';
import '../../domain/entities/photo.dart';
import '../../domain/entities/slideshow_timeline.dart';
import '../../domain/entities/video_project.dart';
import '../../editor_providers.dart';
import 'animation_view_model.dart';
import 'notice_view_model.dart';
import 'photos_state.dart';
import 'playback_hold.dart';
import 'playback_view_model.dart';

final photosViewModelProvider = NotifierProvider<PhotosViewModel, PhotosState>(
  PhotosViewModel.new,
);

/// The photos of the video and their order.
class PhotosViewModel extends Notifier<PhotosState> {
  static const _tooMany = TooManyPhotosFailure(VideoProject.maxPhotos);

  int _nextId = 0;
  bool _isPicking = false;

  @override
  PhotosState build() => const PhotosState();

  Future<void> pick() async {
    if (_isPicking) return;
    if (state.room <= 0) {
      ref.read(noticeViewModelProvider.notifier).show(_tooMany);
      return;
    }
    _isPicking = true;
    final playback = ref.read(playbackViewModelProvider.notifier)
      ..hold(PlaybackHold.picker);
    final result = await ref
        .read(photoRepositoryProvider)
        .pickPhotos(limit: state.room);
    _isPicking = false;
    if (!ref.mounted) return;
    playback.release(PlaybackHold.picker);
    switch (result) {
      case Ok(:final value):
        _add(value);
      case Error(:final error):
        ref.read(noticeViewModelProvider.notifier).show(error);
    }
  }

  /// Brings back photos that were chosen just before the phone closed the app.
  Future<void> recoverLost() async {
    final result = await ref.read(photoRepositoryProvider).recoverLostPhotos();
    if (!ref.mounted) return;
    if (result case Ok(:final value)) _add(value);
  }

  /// Selects a photo. A second tap clears the selection.
  void toggleSelection(int id) {
    if (state.selectedId == id) {
      clearSelection();
      return;
    }
    select(id);
  }

  /// Selects a photo and shows it.
  void select(int id) {
    state = PhotosState(photos: state.photos, selectedId: id);
    _show(state.selectedIndex);
  }

  /// Stops the preview at a photo without selecting it.
  void showStill(int id) {
    final index = state.photos.indexWhere((photo) => photo.id == id);
    if (index < 0) return;
    ref.read(playbackViewModelProvider.notifier).stopAt(_settledAt(index));
  }

  void clearSelection() => state = PhotosState(photos: state.photos);

  /// Puts the photo at [from] in the place [to] and shows it there.
  void move(int from, int to) {
    if (from == to) return;
    final photos = [...state.photos];
    photos.insert(to, photos.removeAt(from));
    state = PhotosState(photos: photos, selectedId: state.selectedId);
    _show(to);
  }

  void removeSelected() {
    state = PhotosState(
      photos: [
        for (final photo in state.photos)
          if (photo.id != state.selectedId) photo,
      ],
    );
    ref.read(playbackViewModelProvider.notifier).seek(Duration.zero);
  }

  void _add(List<String> paths) {
    if (paths.isEmpty) return;
    if (paths.length > state.room) {
      ref.read(noticeViewModelProvider.notifier).show(_tooMany);
    }
    final isFirst = state.isEmpty;
    state = PhotosState(
      photos: [
        ...state.photos,
        for (final path in paths.take(state.room))
          Photo(id: _nextId++, path: path),
      ],
      selectedId: state.selectedId,
    );
    if (isFirst) ref.read(playbackViewModelProvider.notifier).restart();
  }

  void _show(int index) =>
      ref.read(playbackViewModelProvider.notifier).seek(_settledAt(index));

  /// When the photo at [index] has fully come in.
  Duration _settledAt(int index) {
    final id = state.photos[index].id;
    final change = ref.read(animationViewModelProvider).of(id).change;
    return SlideshowTimeline.settledAt(index, change);
  }
}
