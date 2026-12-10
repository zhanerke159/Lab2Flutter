import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:the_meal_db/features/plan/data/plan_entry.dart';
import 'package:the_meal_db/features/plan/in_plan_section.dart';
import 'package:the_meal_db/features/plan/meal_plan_summary.dart';

PlanEntry _entry(
  String id,
  String recipeId,
  DateTime day, {
  bool done = false,
}) {
  return PlanEntry(
    id: id,
    recipeId: recipeId,
    recipeName: 'Meal $recipeId',
    day: day,
    mealType: 'dinner',
    servings: 2,
    done: done,
  );
}

void main() {
  final now = DateTime(2026, 12, 10, 12);

  test('counts only the entries of this meal', () {
    final summary = MealPlanSummary.forMeal('52772', [
      _entry('1', '52772', DateTime(2026, 12, 12)),
      _entry('2', '52772', DateTime(2026, 12, 8), done: true),
      _entry('3', '99999', DateTime(2026, 12, 12)),
    ], now: now);

    expect(summary.total, 2);
    expect(summary.done, 1);
  });

  test('next is the earliest upcoming entry that is not done', () {
    final summary = MealPlanSummary.forMeal('52772', [
      _entry('1', '52772', DateTime(2026, 12, 8)),
      _entry('2', '52772', DateTime(2026, 12, 15)),
      _entry('3', '52772', DateTime(2026, 12, 12)),
    ], now: now);

    expect(summary.next, DateTime(2026, 12, 12));
    expect(summary.nextLabel, '12.12.2026');
  });

  test('a finished future entry is not "next"', () {
    final summary = MealPlanSummary.forMeal('52772', [
      _entry('1', '52772', DateTime(2026, 12, 15), done: true),
    ], now: now);

    expect(summary.total, 1);
    expect(summary.next, isNull);
  });

  test('a meal that is not in the plan gives the empty summary', () {
    final summary = MealPlanSummary.forMeal('52772', [], now: now);

    expect(summary.isEmpty, isTrue);
    expect(summary, MealPlanSummary.empty);
  });

  testWidgets('banner shows count and next date', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: InPlanBanner(
            summary: MealPlanSummary(
              total: 3,
              done: 1,
              next: DateTime(2026, 12, 12),
            ),
          ),
        ),
      ),
    );

    expect(find.text('In your plan: 3× (1 done)'), findsOneWidget);
    expect(find.text('Next: 12.12.2026'), findsOneWidget);
  });

  testWidgets('banner says so when the meal is not planned', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: InPlanBanner(summary: MealPlanSummary.empty)),
      ),
    );

    expect(find.text('Not in your plan yet'), findsOneWidget);
  });
}
