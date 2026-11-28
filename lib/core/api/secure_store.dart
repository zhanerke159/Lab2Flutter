/// Хранилище токена. Настоящее (flutter_secure_storage) напишем позже.
abstract interface class SecureStore {
  Future<String?> readToken();
}
