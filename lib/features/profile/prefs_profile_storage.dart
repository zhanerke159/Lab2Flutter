import 'package:shared_preferences/shared_preferences.dart';

import 'profile_storage.dart';

class PrefsProfileStorage implements ProfileStorage {
  const PrefsProfileStorage(this._prefs);

  final SharedPreferences _prefs;

  static const _key = 'profile_photo_path';
  static const _usernameKey = 'profile_username';

  @override
  Future<String?> readPhotoPath() async => _prefs.getString(_key);

  @override
  Future<void> writePhotoPath(String path) => _prefs.setString(_key, path);

  @override
  Future<String?> readUsername() async => _prefs.getString(_usernameKey);

  @override
  Future<void> writeUsername(String username) =>
      _prefs.setString(_usernameKey, username);

  @override
  Future<void> clearUsername() => _prefs.remove(_usernameKey);
}
