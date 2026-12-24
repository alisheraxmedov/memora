import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/errors/result.dart';
import '../../../connection/presentation/viewmodels/connection_view_model.dart';
import '../../domain/entities/video_project.dart';
import '../../editor_providers.dart';
import 'editor_stage.dart';
import 'editor_view_model.dart';
import 'export_state.dart';
import 'music_view_model.dart';
import 'notice_view_model.dart';
import 'photos_view_model.dart';
import 'playback_view_model.dart';
import 'slideshow_provider.dart';

final exportViewModelProvider = NotifierProvider<ExportViewModel, ExportState>(
  ExportViewModel.new,
);

/// Makes the video, saves it to the gallery and shares it.
class ExportViewModel extends Notifier<ExportState> {
  /// The rest of the bar is for saving to the gallery.
  static const double _createdProgress = 0.99;

  /// Changes with every start and cancel, so that an old run knows to stop.
  int _run = 0;

  @override
  ExportState build() {
    ref.onInternetReturn(() {
      // The video failed only because its music could not be downloaded.
      final isWaiting =
          ref.read(editorViewModelProvider) == EditorStage.failed &&
          state.failure is NoInternetFailure;
      if (isWaiting) unawaited(start());
    });
    return const ExportState();
  }

  Future<void> start() async {
    final photos = ref.read(photosViewModelProvider);
    if (!photos.isEnough || _isExporting) return;
    final run = ++_run;
    ref.read(photosViewModelProvider.notifier).clearSelection();
    ref.read(editorViewModelProvider.notifier).showExporting();

    // Set only when the video was made but could not be saved.
    var path = state.videoPath;
    if (path == null) {
      state = const ExportState();
      final created = await ref
          .read(videoRepositoryProvider)
          .create(_project(), onProgress: (part) => _onProgress(run, part));
      if (!_isCurrent(run)) return;
      switch (created) {
        case Ok(:final value):
          path = value;
        case Error(:final error):
          _fail(error);
          return;
      }
    }
    await _save(path, run);
  }

  void cancel() {
    if (!_isExporting || !state.canCancel) return;
    _run++;
    unawaited(ref.read(videoRepositoryProvider).cancel());
    ref.read(editorViewModelProvider.notifier).showEdit();
  }

  /// Back to editing after a failure. The video may change, so it is made
  /// again next time.
  void returnToEdit() {
    state = const ExportState();
    ref.read(editorViewModelProvider.notifier).showEdit();
  }

  Future<void> share() async {
    final path = state.videoPath;
    if (path == null) return;
    final result = await ref.read(videoRepositoryProvider).share(path);
    if (!ref.mounted) return;
    if (result case Error(:final error)) {
      ref.read(noticeViewModelProvider.notifier).show(error);
    }
  }

  /// Leaves the finished video.
  void startNewVideo() {
    state = const ExportState();
    ref.read(editorViewModelProvider.notifier).goHome();
  }

  bool get _isExporting =>
      ref.read(editorViewModelProvider) == EditorStage.exporting;

  bool _isCurrent(int run) => ref.mounted && run == _run;

  VideoProject _project() => VideoProject(
    slideshow: ref.read(slideshowProvider),
    track: ref.read(musicViewModelProvider).track,
  );

  void _onProgress(int run, double part) {
    if (_isCurrent(run)) state = ExportState(progress: part * _createdProgress);
  }

  Future<void> _save(String path, int run) async {
    state = ExportState(progress: 1, videoPath: path);
    final saved = await ref.read(videoRepositoryProvider).saveToGallery(path);
    if (!_isCurrent(run)) return;
    switch (saved) {
      case Ok():
        ref.read(playbackViewModelProvider.notifier).restart();
        ref.read(editorViewModelProvider.notifier).showDone();
      case Error(:final error):
        _fail(error);
    }
  }

  void _fail(AppFailure failure) {
    state = ExportState(failure: failure, videoPath: state.videoPath);
    ref.read(editorViewModelProvider.notifier).showFailed();
  }
}
