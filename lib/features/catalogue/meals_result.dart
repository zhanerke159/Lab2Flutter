import 'meal.dart';

/// Ответ репозитория: блюда и флаг «данные из кэша» (для баннера офлайн).
class MealsResult {
  const MealsResult(this.meals, {this.isStale = false});

  final List<Meal> meals;

  /// true, если список взят из кэша, потому что нет сети.
  final bool isStale;
}
