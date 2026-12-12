import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import '../catalogue/meal.dart';
import '../catalogue/meal_repository.dart';
import '../plan/data/plan_entry.dart';
import 'shopping_list.dart';
import 'shopping_state.dart';

/// Как показывать список: общим или по блюдам.
enum ShoppingMode { all, byMeal }

class ShoppingNotifier extends ChangeNotifier {
  ShoppingNotifier(this._meals);

  final MealRepository _meals;

  ShoppingState _state = const ShoppingLoading();
  ShoppingState get state => _state;

  ShoppingMode _mode = ShoppingMode.all;
  ShoppingMode get mode => _mode;

  final Set<String> _checked = {};

  bool isChecked(String key) => _checked.contains(key);

  void setMode(ShoppingMode mode) {
    if (mode == _mode) return;
    _mode = mode;
    notifyListeners();
  }

  void toggle(String key) {
    if (!_checked.remove(key)) _checked.add(key);
    notifyListeners();
  }

  /// Ключи всех строк, которые видны в текущем режиме.
  List<String> get _visibleKeys => switch (_state) {
    ShoppingLoaded(:final items, :final groups) => switch (_mode) {
      ShoppingMode.all => [for (final item in items) item.key],
      ShoppingMode.byMeal => [
        for (final group in groups)
          for (final item in group.items) group.keyFor(item),
      ],
    },
    _ => const [],
  };

  /// Производные значения: сколько всего строк и сколько куплено.
  int get totalCount => _visibleKeys.length;
  int get checkedCount => _visibleKeys.where(_checked.contains).length;

  /// Берёт невыполненные приёмы пищи, загружает рецепты и собирает списки.
  Future<void> load(List<PlanEntry> entries) async {
    _state = const ShoppingLoading();
    notifyListeners();
    final ids = {
      for (final e in entries)
        // 'custom' ставит форма плана для блюд, введённых вручную: рецепта нет.
        if (!e.done && e.recipeId != 'custom') e.recipeId,
    };
    try {
      final found = await Future.wait(ids.map(_fetch));
      final meals = found.whereType<Meal>().toList();
      _state = ShoppingLoaded(
        ShoppingList.build(meals),
        ShoppingList.groupByMeal(meals),
      );
    } on ApiException catch (error) {
      _state = ShoppingFailed(error);
    }
    notifyListeners();
  }

  /// Рецепта нет на сервере или ответ пустой: такой пропускаем.
  Future<Meal?> _fetch(String id) async {
    try {
      return await _meals.getById(id);
    } on NotFoundException {
      return null;
    } on BadResponseException {
      return null;
    }
  }
}
