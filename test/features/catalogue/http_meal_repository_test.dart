import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:the_meal_db/core/api/api_client.dart';
import 'package:the_meal_db/core/api/api_exception.dart';
import 'package:the_meal_db/features/catalogue/http_meal_repository.dart';
import 'package:the_meal_db/features/catalogue/meal.dart';
import 'package:the_meal_db/features/catalogue/meal_cache.dart';

class _MemoryCache implements MealCache {
  final data = <String, List<Meal>>{};

  @override
  Future<List<Meal>?> read(String key) async => data[key];

  @override
  Future<void> write(String key, List<Meal> meals) async => data[key] = meals;
}

const _body = '{"meals":[{"idMeal":"1","strMeal":"Soup"}]}';

/// Репозиторий, у которого «сеть» переключается: online / 500.
({HttpMealRepository repo, void Function(String) mode}) _setup(
  MealCache? cache,
) {
  var mode = 'online';
  final mock = MockClient((_) async {
    if (mode == 'offline') throw const SocketException('no network');
    if (mode == 'error') return http.Response('', 500);
    return http.Response(_body, 200);
  });
  final repo = HttpMealRepository(ApiClient(mock, host: 'h'), cache: cache);
  return (repo: repo, mode: (value) => mode = value);
}

void main() {
  test('offline: returns the saved list marked as stale', () async {
    final s = _setup(_MemoryCache());
    final fresh = await s.repo.search('soup');
    expect(fresh.isStale, isFalse);

    s.mode('offline');
    final stale = await s.repo.search('soup');
    expect(stale.isStale, isTrue);
    expect(stale.meals.single.name, 'Soup');
  });

  test('offline with no cache: NoConnectionException', () {
    final s = _setup(null)..mode('offline');
    expect(s.repo.search('soup'), throwsA(isA<NoConnectionException>()));
  });

  test('offline: a query that was never loaded has no cache', () async {
    final s = _setup(_MemoryCache());
    await s.repo.search('soup');
    s.mode('offline');
    expect(s.repo.search('pizza'), throwsA(isA<NoConnectionException>()));
  });

  test('a server error does not fall back to the cache', () async {
    final s = _setup(_MemoryCache());
    await s.repo.search('soup');
    s.mode('error');
    expect(s.repo.search('soup'), throwsA(isA<ServerException>()));
  });
}
