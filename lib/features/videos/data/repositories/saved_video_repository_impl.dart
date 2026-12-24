import 'dart:io';

import 'package:flutter/services.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/services/share_service.dart';
import '../../../../core/services/video_store.dart';
import '../../domain/entities/saved_video.dart';
import '../../domain/repositories/saved_video_repository.dart';

class SavedVideoRepositoryImpl implements SavedVideoRepository {
  const SavedVideoRepositoryImpl(this._store, this._share);

  final VideoStore _store;
  final ShareService _share;

  @override
  Future<Result<List<SavedVideo>>> all() => _guard(
    () async => [
      for (final video in await _store.all())
        SavedVideo(
          path: video.path,
          thumbnailPath: video.thumbnail,
          createdAt: video.createdAt,
          length: video.length,
          bytes: video.bytes,
        ),
    ],
  );

  @override
  Future<Result<void>> delete(SavedVideo video) =>
      _guard(() => _store.delete(video.path));

  @override
  Future<Result<void>> share(SavedVideo video) =>
      _guard(() => _share.shareVideo(video.path));

  static Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Result.ok(await action());
    } on FileSystemException {
      return const Result.error(UnexpectedFailure());
    } on PlatformException {
      return const Result.error(UnexpectedFailure());
    }
  }
}
