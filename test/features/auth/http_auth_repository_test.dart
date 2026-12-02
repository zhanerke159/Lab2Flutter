import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:the_meal_db/core/api/api_client.dart';
import 'package:the_meal_db/core/api/api_exception.dart';
import 'package:the_meal_db/features/auth/http_auth_repository.dart';

HttpAuthRepository _repo(MockClient mock) =>
    HttpAuthRepository(ApiClient(mock, host: 'h'));

void main() {
  test('returns the access token and posts the credentials', () async {
    late http.Request seen;
    final repo = _repo(
      MockClient((request) async {
        seen = request;
        return http.Response(jsonEncode({'accessToken': 'abc'}), 200);
      }),
    );

    final token = await repo.signIn('emilys', 'emilyspass');

    expect(token, 'abc');
    expect(seen.url.path, '/auth/login');
    expect(jsonDecode(seen.body), {
      'username': 'emilys',
      'password': 'emilyspass',
    });
  });

  test('400 -> ClientException', () {
    final repo = _repo(MockClient((_) async => http.Response('', 400)));

    expect(repo.signIn('a', 'b'), throwsA(isA<ClientException>()));
  });

  test('no token in the answer -> BadResponseException', () {
    final repo = _repo(MockClient((_) async => http.Response('{}', 200)));

    expect(
      repo.signIn('a', 'b'),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.message,
          'message',
          contains('Login.accessToken'),
        ),
      ),
    );
  });
}
