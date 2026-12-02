/// Что умеет вход в приложение. AuthNotifier и экраны знают только этот интерфейс.
abstract interface class AuthRepository {
  /// Вход по логину и паролю, возвращает токен.
  /// Ошибки приходят как ApiException.
  Future<String> signIn(String username, String password);
}
