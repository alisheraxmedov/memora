import 'dart:io';

import 'package:flutter/services.dart';
import 'package:gal/gal.dart';
import 'package:pro_video_editor/pro_video_editor.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/errors/result.dart';
import '../../domain/entities/music_source.dart';
import '../../domain/entities/video_project.dart';
import '../../domain/repositories/video_repository.dart';
import '../services/export_workspace.dart';
import '../services/frame_composer.dart';
import '../services/gallery_service.dart';
import '../services/picture_service.dart';
import '../services/render_plan.dart';
import '../../../../core/services/share_service.dart';
import '../../../../core/services/video_store.dart';
import '../../../../core/services/web_client.dart';
import '../../../../core/services/web_exception.dart';
import '../services/video_encoder_service.dart';

class VideoRepositoryImpl implements VideoRepository {
  VideoRepositoryImpl({
    required this._composer,
    required this._pictures,
    required this._encoder,
    required this._gallery,
    required this._share,
    required this._store,
    required this._web,
    this._openWorkspace = ExportWorkspace.open,
  });

  /// How much of the progress the first two steps take.
  static const double _picturesShare = 0.25;
  static const double _stillsShare = 0.2;

  final FrameComposer _composer;
  final PictureService _pictures;
  final VideoEncoderService _encoder;
  final GalleryService _gallery;
  final ShareService _share;
  final VideoStore _store;
  final WebClient _web;
  final Future<ExportWorkspace> Function() _openWorkspace;

  /// Changes with every [create] and [cancel], so an old one knows to stop.
  int _run = 0;

  @override
  Future<Result<String>> create(
    VideoProject project, {
    required void Function(double progress) onProgress,
  }) async {
    final run = ++_run;
    ExportWorkspace? workspace;
    try {
      workspace = await _openWorkspace();
      await _render(project, workspace, run, onProgress);
      final path = await _store.keep(
        video: workspace.video,
        thumbnail: workspace.thumbnail,
        createdAt: DateTime.now(),
        length: project.slideshow.timeline.total,
      );
      await workspace.discard();
      return Result.ok(path);
    } on Exception catch (error) {
      await workspace?.discard();
      return Result.error(
        run == _run ? _creationFailure(error) : const CanceledFailure(),
      );
    }
  }

  @override
  Future<void> cancel() async {
    _run++;
    try {
      await _encoder.cancel();
    } on PlatformException {
      // The task had already ended.
    }
  }

  @override
  Future<Result<void>> saveToGallery(String path) async {
    try {
      if (!await _gallery.requestAccess()) {
        return const Result.error(GalleryPermissionFailure());
      }
      await _gallery.saveVideo(path);
      return const Result.ok(null);
    } on GalException catch (error) {
      return Result.error(switch (error.type) {
        GalExceptionType.permissionDenied => const GalleryPermissionFailure(),
        GalExceptionType.notEnoughSpace => const StorageFullFailure(),
        GalExceptionType.notSupportedFormat ||
        GalExceptionType.unexpected => const UnexpectedFailure(),
      });
    } on PlatformException {
      return const Result.error(UnexpectedFailure());
    }
  }

  @override
  Future<Result<void>> share(String path) async {
    try {
      await _share.shareVideo(path);
      return const Result.ok(null);
    } on PlatformException {
      return const Result.error(UnexpectedFailure());
    }
  }

  Future<void> _render(
    VideoProject project,
    ExportWorkspace workspace,
    int run,
    void Function(double progress) onProgress,
  ) async {
    final track = project.track;
    if (track.source == MusicSource.internet) {
      await _web.download(
        Uri.parse(track.path),
        workspace.music(track),
        isWanted: () => run == _run,
      );
      _checkCurrent(run);
    }

    final count = project.slideshow.length;
    // One by one: decoded photos are large.
    for (var i = 0; i < count; i++) {
      _checkCurrent(run);
      await _pictures.draw(project.slideshow, i, workspace);
      onProgress((i + 1) / count * _picturesShare);
    }
    _checkCurrent(run);

    final plan = RenderPlan(project, workspace, _composer);
    await _encoder.encodeStills(
      plan.stills(),
      workspace.stills,
      onProgress: (part) => onProgress(_picturesShare + part * _stillsShare),
    );
    _checkCurrent(run);

    const before = _picturesShare + _stillsShare;
    await _encoder.encodeVideo(
      plan.video(),
      workspace.video,
      onProgress: (part) => onProgress(before + part * (1 - before)),
    );
    _checkCurrent(run);
  }

  void _checkCurrent(int run) {
    if (run != _run) throw const RenderCanceledException();
  }

  static AppFailure _creationFailure(Exception error) {
    if (error is RenderCanceledException) return const CanceledFailure();
    if (error is WebException) {
      // A host that answered was reached: the song is what is wrong.
      return error.status == null
          ? const NoInternetFailure()
          : const AudioUnreadableFailure();
    }
    final details = switch (error) {
      RenderEncoderException(:final details) => details,
      PlatformException() => NativeFailureDetails.of(error),
      _ => null,
    };
    final isStorageFull =
        (details?.isOutOfStorage ?? false) ||
        (error is FileSystemException &&
            error.osError?.errorCode == NativeFailureDetails.posixErrorNoSpace);
    return isStorageFull
        ? const StorageFullFailure()
        : const UnexpectedFailure();
  }
}
