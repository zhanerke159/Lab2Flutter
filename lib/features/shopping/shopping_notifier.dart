import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import '../catalogue/meal.dart';
import '../catalogue/meal_repository.dart';
import '../plan/data/plan_entry.dart';
import 'shopping_list.dart';
import 'shopping_state.dart';

class ShoppingNotifier extends ChangeNotifier {
  ShoppingNotifier(this._meals);

  final MealRepository _meals;

  ShoppingState _state = const ShoppingLoading();
  ShoppingState get state => _state;

  final Set<String> _checked = {};

  bool isChecked(String key) => _checked.contains(key);

  /// Производное значение: сколько продуктов уже куплено.
  int get checkedCount => switch (_state) {
    ShoppingLoaded(:final items) =>
      items.where((i) => _checked.contains(i.key)).length,
    _ => 0,
  };

  void toggle(String key) {
    if (!_checked.remove(key)) _checked.add(key);
    notifyListeners();
  }

  /// Берёт невыполненные приёмы пищи, загружает рецепты и собирает список.
  Future<void> load(List<PlanEntry> entries) async {
    _state = const ShoppingLoading();
    notifyListeners();
    final ids = {
      for (final e in entries)
        // 'custom' ставит форма плана для блюд, введённых вручную: у них нет рецепта.
        if (!e.done && e.recipeId != 'custom') e.recipeId,
    };
    try {
      final found = await Future.wait(ids.map(_fetch));
      final meals = found.whereType<Meal>().toList();
      _state = ShoppingLoaded(ShoppingList.build(meals));
    } on ApiException catch (error) {
      _state = ShoppingFailed(error);
    }
    notifyListeners();
  }

  /// Рецепт мог пропасть с сервера: такой пропускаем, остальные берём.
  /// Рецепта нет на сервере (блюдо добавлено вручную) или ответ пустой:
  /// такой пропускаем, остальные берём.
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
