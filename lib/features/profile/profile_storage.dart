/// Где запоминается путь к фото между запусками.
abstract interface class ProfileStorage {
  Future<String?> readPhotoPath();

  Future<void> writePhotoPath(String path);

  /// Логин, с которым вошли: показывается в профиле.
  Future<String?> readUsername();

  Future<void> writeUsername(String username);

  Future<void> clearUsername();
}
