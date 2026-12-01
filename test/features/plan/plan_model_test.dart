import 'package:flutter_test/flutter_test.dart';
import 'package:the_meal_db/features/plan/data/fake_plan_repository.dart';
import 'package:the_meal_db/features/plan/data/plan_entry.dart';
import 'package:the_meal_db/features/plan/plan_model.dart';

void main() {
  test('load fills items sorted by day', () async {
    final model = PlanModel(FakePlanRepository());

    await model.load();

    expect(model.items.length, 3);
    expect(model.items.first.id, '3');
    expect(model.error, isNull);
    expect(model.loading, false);
  });

  test('load keeps the error when the repository fails', () async {
    final failure = Exception('offline');
    final model = PlanModel(FakePlanRepository(error: failure));

    await model.load();

    expect(model.error, failure);
    expect(model.items, isEmpty);
  });

  test('remove drops the item only after the server answered', () async {
    final model = PlanModel(FakePlanRepository());
    await model.load();

    await model.remove('1');

    expect(model.items.any((e) => e.id == '1'), false);
  });

  test('save of a new entry adds it with the server id', () async {
    final model = PlanModel(FakePlanRepository());
    await model.load();
    final draft = PlanEntry(
      id: '',
      recipeId: '9',
      recipeName: 'Pancakes',
      day: DateTime.utc(2026, 12, 10),
      mealType: 'breakfast',
      servings: 2,
      done: false,
    );

    final saved = await model.save(draft);

    expect(saved.id, isNotEmpty);
    expect(model.items.length, 4);
  });
}
