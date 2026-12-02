import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:the_meal_db/core/api/api_client.dart';
import 'package:the_meal_db/core/api/api_exception.dart';
import 'package:the_meal_db/features/plan/data/http_plan_repository.dart';
import 'package:the_meal_db/features/plan/data/plan_entry.dart';

const _item = <String, Object?>{
  'id': '1',
  'recipeId': '52772',
  'recipeName': 'Soup',
  'thumbUrl': null,
  'day': '2026-12-03T00:00:00.000Z',
  'mealType': 'dinner',
  'servings': 2,
  'done': false,
  'notes': null,
};

HttpPlanRepository _repo(MockClient mock) =>
    HttpPlanRepository(ApiClient(mock, host: 'h'));

void main() {
  test('getAll parses the list', () async {
    final repo = _repo(
      MockClient((_) async => http.Response(jsonEncode([_item]), 200)),
    );

    final entries = await repo.getAll();

    expect(entries.single.recipeName, 'Soup');
  });

  test('404 -> NotFoundException', () {
    final repo = _repo(MockClient((_) async => http.Response('', 404)));

    expect(repo.getById('9'), throwsA(isA<NotFoundException>()));
  });

  test('500 -> ServerException', () {
    final repo = _repo(MockClient((_) async => http.Response('', 500)));

    expect(repo.getAll(), throwsA(isA<ServerException>()));
  });

  test('no network -> NoConnectionException', () {
    final repo = _repo(
      MockClient((_) async => throw const SocketException('x')),
    );

    expect(repo.getAll(), throwsA(isA<NoConnectionException>()));
  });

  test('a wrong field type -> BadResponseException with the field', () {
    final bad = {..._item, 'servings': 'two'};
    final repo = _repo(
      MockClient((_) async => http.Response(jsonEncode([bad]), 200)),
    );

    expect(
      repo.getAll(),
      throwsA(
        isA<BadResponseException>().having(
              (e) => e.message,
          'message',
          contains('PlanEntry.servings'),
        ),
      ),
    );
  });

  test('create sends POST without id and returns the server id', () async {
    late http.Request seen;
    final repo = _repo(
      MockClient((request) async {
        seen = request;
        return http.Response(jsonEncode({..._item, 'id': '7'}), 201);
      }),
    );
    final draft = PlanEntry(
      id: '',
      recipeId: '52772',
      recipeName: 'Soup',
      day: DateTime.utc(2026, 12, 3),
      mealType: 'dinner',
      servings: 2,
      done: false,
    );

    final saved = await repo.create(draft);

    expect(seen.method, 'POST');
    expect(seen.url.path, '/mealplans');
    expect(jsonDecode(seen.body), isNot(contains('id')));
    expect(saved.id, '7');
  });

  test('delete sends DELETE to the item address', () async {
    late http.Request seen;
    final repo = _repo(
      MockClient((request) async {
        seen = request;
        return http.Response('{}', 200);
      }),
    );

    await repo.delete('5');

    expect(seen.method, 'DELETE');
    expect(seen.url.path, '/mealplans/5');
  });
}