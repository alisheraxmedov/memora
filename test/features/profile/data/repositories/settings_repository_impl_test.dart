import 'package:flutter_test/flutter_test.dart';
import 'package:memora/features/profile/data/repositories/settings_repository_impl.dart';
import 'package:memora/features/profile/data/services/preferences_service.dart';
import 'package:memora/features/profile/domain/entities/app_language.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  group('SettingsRepositoryImpl', () {
    late SettingsRepositoryImpl repository;

    setUp(() {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      repository = SettingsRepositoryImpl(
        PreferencesService(SharedPreferencesAsync()),
      );
    });

    test('should remember the language when it is saved', () async {
      // Act
      await repository.saveLanguage(AppLanguage.russian);

      // Assert
      expect(await repository.loadLanguage(), AppLanguage.russian);
    });

    test('should follow the phone when the choice is taken back', () async {
      // Arrange
      await repository.saveLanguage(AppLanguage.russian);

      // Act
      await repository.saveLanguage(null);

      // Assert
      expect(await repository.loadLanguage(), isNull);
    });
  });
}
