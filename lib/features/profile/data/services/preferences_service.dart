import 'package:shared_preferences/shared_preferences.dart';

/// Small values kept on the phone.
interface class PreferencesService {
  const PreferencesService(this._preferences);

  final SharedPreferencesAsync _preferences;

  Future<String?> read(String key) => _preferences.getString(key);

  Future<void> write(String key, String value) =>
      _preferences.setString(key, value);

  Future<void> remove(String key) => _preferences.remove(key);
}
