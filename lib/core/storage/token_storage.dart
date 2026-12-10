import '../api/secure_store.dart';

/// Токен можно ещё и записать и удалить. ApiClient видит только чтение.
abstract interface class TokenStorage implements SecureStore {
  Future<void> writeToken(String token);

  Future<void> deleteToken();
}
