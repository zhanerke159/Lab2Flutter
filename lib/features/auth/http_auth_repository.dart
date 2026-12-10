import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../../core/api/json_reader.dart';
import 'auth_repository.dart';

class HttpAuthRepository implements AuthRepository {
  HttpAuthRepository(this._api);

  final ApiClient _api;

  @override
  Future<String> signIn(String username, String password) async {
    final json = await _api.post(
      '/auth/login',
      body: {'username': username, 'password': password},
    );
    if (json is! Map<String, dynamic>) {
      throw const BadResponseException('Login: expected an object');
    }
    return requiredString(json, 'accessToken', 'Login');
  }
}
