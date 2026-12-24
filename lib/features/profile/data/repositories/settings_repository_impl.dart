import 'package:flutter/services.dart';

import '../../domain/entities/app_language.dart';
import '../../domain/repositories/settings_repository.dart';
import '../services/preferences_service.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  const SettingsRepositoryImpl(this._preferences);

  static const String _languageKey = 'language';

  final PreferencesService _preferences;

  @override
  Future<AppLanguage?> loadLanguage() async {
    try {
      return AppLanguage.fromCode(await _preferences.read(_languageKey));
    } on PlatformException {
      return null; // The app can always follow the phone.
    }
  }

  @override
  Future<void> saveLanguage(AppLanguage? language) async {
    try {
      if (language == null) {
        await _preferences.remove(_languageKey);
      } else {
        await _preferences.write(_languageKey, language.code);
      }
    } on PlatformException {
      // The choice still holds until the app is closed.
    }
  }
}
