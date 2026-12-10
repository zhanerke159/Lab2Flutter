import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:the_meal_db/core/api/api_client.dart';
import 'package:the_meal_db/core/api/api_exception.dart';
import 'package:the_meal_db/core/api/secure_store.dart';

class _Store implements SecureStore {
  _Store(this.token);
  final String? token;

  @override
  Future<String?> readToken() async => token;
}

ApiClient _client(int status, {String? token, required void Function() hook}) {
  return ApiClient(
    MockClient((_) async => http.Response('', status)),
    host: 'example.com',
    store: _Store(token),
    onUnauthorized: hook,
  );
}

void main() {
  test('401 with a token calls onUnauthorized once and still throws', () async {
    var calls = 0;
    final api = _client(401, token: 'abc', hook: () => calls++);

    await expectLater(api.get('/x'), throwsA(isA<UnauthorizedException>()));
    expect(calls, 1);
  });

  test(
    '401 without a token is a wrong login, not an expired session',
    () async {
      var calls = 0;
      final api = _client(401, hook: () => calls++);

      await expectLater(api.get('/x'), throwsA(isA<UnauthorizedException>()));
      expect(calls, 0);
    },
  );

  test('other statuses never call onUnauthorized', () async {
    var calls = 0;
    for (final status in [200, 404, 500]) {
      final api = _client(status, token: 'abc', hook: () => calls++);
      try {
        await api.get('/x');
      } on ApiException {
        // ожидаемо для 404 и 500
      }
    }
    expect(calls, 0);
  });
}
