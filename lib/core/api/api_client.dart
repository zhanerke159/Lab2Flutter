import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
//отправляет HTTP-запросы
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'api_exception.dart';
import 'secure_store.dart';

/// Единственное место, где выполняются HTTP-запросы.
class ApiClient {
  ApiClient(
    this._client, {
    required this.host,
    this.store,
    this.timeout = defaultTimeout,
  });

  /// Боевой клиент. Нужен, чтобы main.dart не импортировал package:http.
  ApiClient.live({required String host, SecureStore? store})
    : this(http.Client(), host: host, store: store);

  /// Таймаут в одном месте.
  static const defaultTimeout = Duration(seconds: 10);

  final http.Client _client;
  final String host;
  final SecureStore? store;
  final Duration timeout;

  Future<dynamic> get(String path, {Map<String, String>? query}) =>
      _request('GET', path, query: query);

  Future<dynamic> post(String path, {Object? body}) =>
      _request('POST', path, body: body);

  Future<dynamic> put(String path, {Object? body}) =>
      _request('PUT', path, body: body);

  Future<dynamic> delete(String path) => _request('DELETE', path);

  Future<dynamic> _request(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
  }) async {
    final uri = Uri.https(host, path, query);
    final headers = <String, String>{'Content-Type': 'application/json'};
    final token = await store?.readToken();
    if (token != null) headers['Authorization'] = 'Bearer $token';

    final watch = Stopwatch()..start();
    final response = await _send(method, uri, headers, body);
    if (kDebugMode) {
      // Токен в лог не пишем.
      log(
        '$method $path ${response.statusCode} ${watch.elapsedMilliseconds}ms',
        name: 'api',
      );
    }
    _check(response);
    return _decode(response);
  }

  Future<http.Response> _send(
    String method,
    Uri uri,
    Map<String, String> headers,
    Object? body,
  ) async {
    final encoded = body == null ? null : jsonEncode(body);
    try {
      final Future<http.Response> future = switch (method) {
        'GET' => _client.get(uri, headers: headers),
        'POST' => _client.post(uri, headers: headers, body: encoded),
        'PUT' => _client.put(uri, headers: headers, body: encoded),
        _ => _client.delete(uri, headers: headers),
      };
      return await future.timeout(timeout);
    } on SocketException {
      throw const NoConnectionException();
    } on http.ClientException {
      // На вебе сетевая ошибка приходит как ClientException пакета http.
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException('Request timed out');
    }
  }

  void _check(http.Response r) {
    final code = r.statusCode;
    if (code >= 200 && code < 300) return;
    if (code == 401) throw const UnauthorizedException();
    if (code == 404) throw const NotFoundException();
    if (code >= 500) throw ServerException(code);
    throw ClientException(code);
  }

  dynamic _decode(http.Response r) {
    if (r.body.isEmpty) return null; // например 204 No Content
    try {
      return jsonDecode(utf8.decode(r.bodyBytes));
    } on FormatException {
      throw const BadResponseException('Response is not valid JSON');
    }
  }
}
