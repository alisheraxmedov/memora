import '../entities/app_language.dart';

/// What the person has set in the app.
abstract interface class SettingsRepository {
  /// Null when the app follows the language of the phone.
  Future<AppLanguage?> loadLanguage();

  Future<void> saveLanguage(AppLanguage? language);
}
