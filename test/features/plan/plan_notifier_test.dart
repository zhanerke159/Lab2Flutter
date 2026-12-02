import 'package:flutter_test/flutter_test.dart';
import 'package:the_meal_db/core/api/api_exception.dart';
import 'package:the_meal_db/features/plan/data/fake_plan_repository.dart';
import 'package:the_meal_db/features/plan/data/plan_entry.dart';
import 'package:the_meal_db/features/plan/plan_notifier.dart';
import 'package:the_meal_db/features/plan/plan_state.dart';

void main() {
  test('starts in loading state', () {
    expect(PlanNotifier(FakePlanRepository()).state, isA<PlanLoading>());
  });

  test('data -> Loaded, sorted by day', () async {
    final notifier = PlanNotifier(FakePlanRepository());

    await notifier.load();

    final state = notifier.state as PlanLoaded;
    expect(state.entries.length, 3);
    expect(state.entries.first.id, '3');
    expect(state.doneCount, 1);
  });

  test('NoConnection -> Failed with that error', () async {
    final notifier = PlanNotifier(
      FakePlanRepository(failure: const NoConnectionException()),
    );

    await notifier.load();

    expect((notifier.state as PlanFailed).error, isA<NoConnectionException>());
  });

  test('retry after a failure loads the data', () async {
    final repo = FakePlanRepository(failure: const NoConnectionException());
    final notifier = PlanNotifier(repo);
    await notifier.load();

    repo.failure = null;
    await notifier.retry();

    expect(notifier.state, isA<PlanLoaded>());
  });

  test('save of a new entry adds it with the server id', () async {
    final notifier = PlanNotifier(FakePlanRepository());
    await notifier.load();
    final draft = PlanEntry(
      id: '',
      recipeId: '9',
      recipeName: 'Pancakes',
      day: DateTime.utc(2026, 12, 10),
      mealType: 'breakfast',
      servings: 2,
      done: false,
    );

    final saved = await notifier.save(draft);

    expect(saved.id, isNotEmpty);
    expect((notifier.state as PlanLoaded).entries.length, 4);
  });

  test('remove keeps the item when the server fails', () async {
    final repo = FakePlanRepository();
    final notifier = PlanNotifier(repo);
    await notifier.load();
    repo.failure = const ServerException(500);

    await expectLater(notifier.remove('1'), throwsA(isA<ServerException>()));

    expect((notifier.state as PlanLoaded).entries.length, 3);
    expect(notifier.busy, isFalse);
  });

  test('remove drops the item after the server answered', () async {
    final notifier = PlanNotifier(FakePlanRepository());
    await notifier.load();

    await notifier.remove('1');

    final ids = (notifier.state as PlanLoaded).entries.map((e) => e.id);
    expect(ids, isNot(contains('1')));
  });

  test('no notification after dispose', () async {
    final notifier = PlanNotifier(
      FakePlanRepository(delay: const Duration(milliseconds: 10)),
    );
    final future = notifier.load();
    notifier.dispose();

    await future;
  });
}
