import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:the_meal_db/core/api/api_exception.dart';
import 'package:the_meal_db/features/catalogue/catalogue_notifier.dart';
import 'package:the_meal_db/features/catalogue/catalogue_state.dart';
import 'package:the_meal_db/features/catalogue/fake_meal_repository.dart';
import 'package:the_meal_db/features/catalogue/meal.dart';
import 'package:the_meal_db/features/catalogue/meal_repository.dart';
import 'package:the_meal_db/features/catalogue/meals_result.dart';

/// Репозиторий, ответами которого управляет тест.
class _ScriptedRepository implements MealRepository {
  final calls = <String, Completer<MealsResult>>{};

  @override
  Future<MealsResult> search(String query) =>
      (calls[query] = Completer<MealsResult>()).future;

  @override
  Future<MealsResult> filterByCategory(String category) =>
      throw UnimplementedError();

  @override
  Future<Meal> getById(String id) => throw UnimplementedError();

  @override
  Future<List<String>> categories() => throw UnimplementedError();
}

MealsResult _result(String name) => MealsResult([Meal(id: name, name: name)]);

void main() {
  test('starts in loading state', () {
    expect(
      CatalogueNotifier(FakeMealRepository()).state,
      isA<CatalogueLoading>(),
    );
  });

  test('data -> Loaded with meals', () async {
    final notifier = CatalogueNotifier(FakeMealRepository());
    await notifier.load();
    final state = notifier.state as CatalogueLoaded;
    expect(state.meals, isNotEmpty);
    expect(state.isStale, isFalse);
  });

  test('NoConnection -> Failed with that error', () async {
    final notifier = CatalogueNotifier(
      FakeMealRepository(failure: const NoConnectionException()),
    );
    await notifier.load();
    final state = notifier.state as CatalogueFailed;
    expect(state.error, isA<NoConnectionException>());
  });

  test('nothing found -> Loaded and empty', () async {
    final notifier = CatalogueNotifier(FakeMealRepository());
    await notifier.search('zzzzz');
    expect((notifier.state as CatalogueLoaded).isEmpty, isTrue);
  });

  test('retry after a failure loads the data', () async {
    final repo = FakeMealRepository(failure: const NoConnectionException());
    final notifier = CatalogueNotifier(repo);
    await notifier.load();
    repo.failure = null;
    await notifier.retry();
    expect(notifier.state, isA<CatalogueLoaded>());
  });

  test('an outdated answer is ignored', () async {
    final repo = _ScriptedRepository();
    final notifier = CatalogueNotifier(repo);
    final first = notifier.search('a');
    final second = notifier.search('b');
    repo.calls['b']!.complete(_result('b'));
    repo.calls['a']!.complete(_result('a')); // пришёл позже, но он старый
    await Future.wait([first, second]);
    final state = notifier.state as CatalogueLoaded;
    expect(state.meals.single.name, 'b');
  });

  test('no notification after dispose', () async {
    final repo = _ScriptedRepository();
    final notifier = CatalogueNotifier(repo);
    final future = notifier.load();
    notifier.dispose();
    repo.calls['']!.complete(_result('x'));
    await future; // не должно бросить исключение
  });
}
