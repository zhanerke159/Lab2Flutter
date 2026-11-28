import 'meal.dart';

/// Где лежит последний удачный список блюд для каждого поискового запроса.
abstract interface class MealCache {
  /// Сохранённый список или null, если для этого запроса ничего нет.
  Future<List<Meal>?> read(String key);

  Future<void> write(String key, List<Meal> meals);
}
