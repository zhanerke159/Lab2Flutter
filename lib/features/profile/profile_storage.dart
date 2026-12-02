/// Где запоминается путь к фото между запусками.
abstract interface class ProfileStorage {
  Future<String?> readPhotoPath();

  Future<void> writePhotoPath(String path);
}