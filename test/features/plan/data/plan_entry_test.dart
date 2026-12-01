import 'package:flutter_test/flutter_test.dart';
import 'package:the_meal_db/features/plan/data/plan_entry.dart';
import 'package:the_meal_db/features/plan/data/plan_status.dart';

void main() {
  final json = {
    'id': '1',
    'recipeId': '52772',
    'recipeName': 'Teriyaki Chicken Casserole',
    'thumbUrl':
        'https://www.themealdb.com/images/media/meals/wvpsxx1468256321.jpg',
    'day': '2026-12-03T00:00:00.000Z',
    'mealType': 'dinner',
    'servings': 2,
    'done': false,
    'notes': 'test',
  };

  group('PlanEntry.fromJson', () {
    test('parses a valid object', () {
      final entry = PlanEntry.fromJson(json);

      expect(entry.id, '1');
      expect(entry.recipeName, 'Teriyaki Chicken Casserole');
      expect(entry.servings, 2);
      expect(entry.done, false);
      expect(entry.day, DateTime.utc(2026, 12, 3));
    });

    test('accepts missing optional fields', () {
      final copy = Map<String, dynamic>.from(json)
        ..remove('thumbUrl')
        ..remove('notes');

      final entry = PlanEntry.fromJson(copy);

      expect(entry.thumbUrl, isNull);
      expect(entry.notes, isNull);
    });

    test('throws on a wrong field type', () {
      final bad = Map<String, dynamic>.from(json)..['servings'] = 'two';

      expect(() => PlanEntry.fromJson(bad), throwsA(isA<TypeError>()));
    });

    test('toJson and fromJson give the same object back', () {
      final entry = PlanEntry.fromJson(json);

      expect(PlanEntry.fromJson(entry.toJson()), entry);
    });
  });

  group('PlanEntry.statusOn', () {
    final now = DateTime(2026, 12, 3, 12);

    PlanEntry entryOn(DateTime day, {bool done = false}) {
      return PlanEntry(
        id: '1',
        recipeId: '1',
        recipeName: 'Soup',
        day: day,
        mealType: 'lunch',
        servings: 1,
        done: done,
      );
    }

    test('done wins over the date', () {
      expect(
        entryOn(DateTime(2026, 12, 1), done: true).statusOn(now),
        PlanStatus.done,
      );
    });

    test('same day is today', () {
      expect(entryOn(DateTime(2026, 12, 3)).statusOn(now), PlanStatus.today);
    });

    test('earlier day is overdue', () {
      expect(entryOn(DateTime(2026, 12, 2)).statusOn(now), PlanStatus.overdue);
    });

    test('later day is upcoming', () {
      expect(entryOn(DateTime(2026, 12, 4)).statusOn(now), PlanStatus.upcoming);
    });
  });
}
