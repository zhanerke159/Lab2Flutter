import 'package:shared_preferences/shared_preferences.dart';

import 'profile_storage.dart';

class PrefsProfileStorage implements ProfileStorage {
  const PrefsProfileStorage(this._prefs);

  final SharedPreferences _prefs;

  static const _key = 'profile_photo_path';

  @override
  Future<String?> readPhotoPath() async => _prefs.getString(_key);

  @override
  Future<void> writePhotoPath(String path) => _prefs.setString(_key, path);
}