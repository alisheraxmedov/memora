import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memora/core/errors/app_failure.dart';
import 'package:memora/core/errors/result.dart';
import 'package:memora/features/editor/data/repositories/music_repository_impl.dart';
import 'package:memora/features/editor/data/services/audio_picker_service.dart';
import 'package:memora/features/editor/domain/entities/music_track.dart';

class _FakeAudioPickerService implements AudioPickerService {
  _FakeAudioPickerService(this._answer);

  final ({String name, String path})? Function() _answer;

  @override
  Future<({String name, String path})?> pick() async => _answer();
}

void main() {
  group('MusicRepositoryImpl', () {
    test('should name the track without the extension when picked', () async {
      // Arrange
      final repository = MusicRepositoryImpl(
        _FakeAudioPickerService(() => (name: 'Yor. Yor.mp3', path: '/y.mp3')),
      );

      // Act
      final result = await repository.pickFromPhone();

      // Assert
      expect(
        (result as Ok<MusicTrack?>).value,
        const MusicTrack.fromPhone(name: 'Yor. Yor', path: '/y.mp3'),
      );
    });

    test('should return null when the picker is closed', () async {
      // Arrange
      final repository = MusicRepositoryImpl(
        _FakeAudioPickerService(() => null),
      );

      // Act
      final result = await repository.pickFromPhone();

      // Assert
      expect((result as Ok<MusicTrack?>).value, isNull);
    });

    test('should return a failure when the picker breaks', () async {
      // Arrange
      final repository = MusicRepositoryImpl(
        _FakeAudioPickerService(() => throw PlatformException(code: 'x')),
      );

      // Act
      final result = await repository.pickFromPhone();

      // Assert
      expect(
        (result as Error<MusicTrack?>).error,
        isA<AudioUnreadableFailure>(),
      );
    });
  });
}
