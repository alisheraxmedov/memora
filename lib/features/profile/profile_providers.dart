import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/repositories/settings_repository_impl.dart';
import 'data/services/preferences_service.dart';
import 'domain/entities/app_language.dart';
import 'domain/repositories/settings_repository.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepositoryImpl(PreferencesService(SharedPreferencesAsync())),
);

/// The language that was saved, read before the first frame so that the app
/// does not start in another one.
final savedLanguageProvider = Provider<AppLanguage?>((ref) => null);
