import 'package:memora/features/profile/domain/entities/app_language.dart';
import 'package:memora/features/profile/domain/repositories/settings_repository.dart';

class FakeSettingsRepository implements SettingsRepository {
  AppLanguage? language;

  @override
  Future<AppLanguage?> loadLanguage() async => language;

  @override
  Future<void> saveLanguage(AppLanguage? language) async =>
      this.language = language;
}
