import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:the_meal_db/core/api/api_client.dart';
import 'package:the_meal_db/core/api/api_exception.dart';
import 'package:the_meal_db/core/api/secure_store.dart';

class _FakeStore implements SecureStore {
  @override
  Future<String?> readToken() async => 'abc';
}

ApiClient _client(MockClient mock, {Duration? timeout, SecureStore? store}) =>
    ApiClient(
      mock,
      host: 'example.com',
      store: store,
      timeout: timeout ?? ApiClient.defaultTimeout,
    );

void main() {
  test('200 returns decoded JSON', () async {
    final api = _client(MockClient((_) async => http.Response('{"a":1}', 200)));
    expect(await api.get('/x'), {'a': 1});
  });

  test('204 returns null', () async {
    final api = _client(MockClient((_) async => http.Response('', 204)));
    expect(await api.delete('/x'), isNull);
  });

  test('404 -> NotFoundException', () {
    final api = _client(MockClient((_) async => http.Response('', 404)));
    expect(api.get('/x'), throwsA(isA<NotFoundException>()));
  });

  test('401 -> UnauthorizedException', () {
    final api = _client(MockClient((_) async => http.Response('', 401)));
    expect(api.get('/x'), throwsA(isA<UnauthorizedException>()));
  });

  test('500 -> ServerException with status', () {
    final api = _client(MockClient((_) async => http.Response('', 500)));
    expect(
      api.get('/x'),
      throwsA(isA<ServerException>().having((e) => e.status, 'status', 500)),
    );
  });

  test('SocketException -> NoConnectionException', () {
    final api = _client(
      MockClient((_) async => throw const SocketException('x')),
    );
    expect(api.get('/x'), throwsA(isA<NoConnectionException>()));
  });

  test('bad JSON -> BadResponseException', () {
    final api = _client(MockClient((_) async => http.Response('<html>', 200)));
    expect(api.get('/x'), throwsA(isA<BadResponseException>()));
  });

  test('no answer -> NoConnectionException after timeout', () {
    final never = Completer<http.Response>();
    final api = _client(
      MockClient((_) => never.future),
      timeout: const Duration(milliseconds: 50),
    );
    expect(api.get('/x'), throwsA(isA<NoConnectionException>()));
  });

  test('adds Bearer header from the store', () async {
    String? auth;
    final api = _client(
      MockClient((req) async {
        auth = req.headers['Authorization'];
        return http.Response('{}', 200);
      }),
      store: _FakeStore(),
    );
    await api.get('/x');
    expect(auth, 'Bearer abc');
  });
}
