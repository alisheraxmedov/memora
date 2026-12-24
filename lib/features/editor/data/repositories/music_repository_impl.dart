import 'package:flutter/services.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/errors/result.dart';
import '../../domain/entities/music_track.dart';
import '../../domain/repositories/music_repository.dart';
import '../services/audio_picker_service.dart';

class MusicRepositoryImpl implements MusicRepository {
  const MusicRepositoryImpl(this._picker);

  final AudioPickerService _picker;

  @override
  Future<Result<MusicTrack?>> pickFromPhone() async {
    try {
      final file = await _picker.pick();
      if (file == null) return const Result.ok(null);
      return Result.ok(
        MusicTrack.fromPhone(name: _title(file.name), path: file.path),
      );
    } on PlatformException {
      return const Result.error(AudioUnreadableFailure());
    }
  }

  /// The file name without its extension.
  static String _title(String fileName) {
    final dot = fileName.lastIndexOf('.');
    return dot > 0 ? fileName.substring(0, dot) : fileName;
  }
}
