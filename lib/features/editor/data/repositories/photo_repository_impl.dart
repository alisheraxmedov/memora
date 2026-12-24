import 'package:flutter/services.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/errors/result.dart';
import '../../domain/repositories/photo_repository.dart';
import '../services/photo_picker_service.dart';

class PhotoRepositoryImpl implements PhotoRepository {
  const PhotoRepositoryImpl(this._picker);

  final PhotoPickerService _picker;

  @override
  Future<Result<List<String>>> pickPhotos({required int limit}) async {
    try {
      return Result.ok(await _picker.pick(limit: limit));
    } on PlatformException {
      return const Result.error(PhotosUnavailableFailure());
    }
  }

  @override
  Future<Result<List<String>>> recoverLostPhotos() async {
    try {
      return Result.ok(await _picker.retrieveLost());
    } on PlatformException {
      return const Result.error(PhotosUnavailableFailure());
    } on UnimplementedError {
      return const Result.ok([]); // Only Android can lose photos this way.
    }
  }
}
