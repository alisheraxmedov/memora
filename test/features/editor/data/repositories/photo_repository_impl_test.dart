import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memora/core/errors/app_failure.dart';
import 'package:memora/core/errors/result.dart';
import 'package:memora/features/editor/data/repositories/photo_repository_impl.dart';
import 'package:memora/features/editor/data/services/photo_picker_service.dart';

class _FakePhotoPickerService implements PhotoPickerService {
  _FakePhotoPickerService(this._answer);

  final List<String> Function() _answer;

  @override
  Future<List<String>> pick({required int limit}) async => _answer();

  @override
  Future<List<String>> retrieveLost() async => _answer();
}

void main() {
  group('PhotoRepositoryImpl', () {
    test('should return the paths when photos are picked', () async {
      // Arrange
      final repository = PhotoRepositoryImpl(
        _FakePhotoPickerService(() => ['a', 'b']),
      );

      // Act
      final result = await repository.pickPhotos(limit: 30);

      // Assert
      expect((result as Ok<List<String>>).value, ['a', 'b']);
    });

    test('should return a failure when the picker breaks', () async {
      // Arrange
      final repository = PhotoRepositoryImpl(
        _FakePhotoPickerService(() => throw PlatformException(code: 'x')),
      );

      // Act
      final result = await repository.pickPhotos(limit: 30);

      // Assert
      expect(
        (result as Error<List<String>>).error,
        isA<PhotosUnavailableFailure>(),
      );
    });

    test('should return nothing when the phone cannot lose photos', () async {
      // Arrange
      final repository = PhotoRepositoryImpl(
        _FakePhotoPickerService(() => throw UnimplementedError()),
      );

      // Act
      final result = await repository.recoverLostPhotos();

      // Assert
      expect((result as Ok<List<String>>).value, isEmpty);
    });
  });
}
