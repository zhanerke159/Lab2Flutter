import '../../core/api/api_exception.dart';
import 'auth_repository.dart';

/// Вход без сети: пароль из четырёх и более символов подходит.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.failure});

  ApiException? failure;

  @override
  Future<String> signIn(String username, String password) async {
    final error = failure;
    if (error != null) throw error;
    if (password.length < 4) throw const ClientException(400);
    return 'fake-token-$username';
  }
}
