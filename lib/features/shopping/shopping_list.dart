import '../catalogue/meal.dart';

/// Одна строка списка: продукт и все его количества.
class ShoppingItem {
  const ShoppingItem({
    required this.key,
    required this.name,
    required this.amount,
  });

  /// Ключ для слияния: имя в нижнем регистре без пробелов по краям.
  final String key;
  final String name;

  /// Например "1.2 kg + 500 g". Пусто, если количества нет.
  final String amount;
}

/// Продукты одного блюда (режим «By meal»).
class ShoppingGroup {
  const ShoppingGroup({
    required this.mealId,
    required this.mealName,
    required this.items,
  });

  final String mealId;
  final String mealName;
  final List<ShoppingItem> items;

  /// Ключ галочки: один и тот же продукт в разных блюдах отмечается отдельно.
  String keyFor(ShoppingItem item) => '$mealId:${item.key}';
}

abstract final class ShoppingList {
  /// Общий список: одинаковые продукты из всех рецептов склеены.
  static List<ShoppingItem> build(List<Meal> meals) {
    final names = <String, String>{};
    final amounts = <String, List<String>>{};
    for (final meal in meals) {
      for (final ingredient in meal.ingredients) {
        final name = ingredient.name.trim();
        if (name.isEmpty) continue;
        final key = name.toLowerCase();
        names.putIfAbsent(key, () => name);
        final list = amounts.putIfAbsent(key, () => <String>[]);
        final measure = ingredient.measure?.trim();
        if (measure != null && measure.isNotEmpty) list.add(measure);
      }
    }
    final keys = names.keys.toList()..sort();
    return [
      for (final key in keys)
        ShoppingItem(
          key: key,
          name: names[key]!,
          amount: amounts[key]!.join(' + '),
        ),
    ];
  }

  /// Раздельный список: по группе на каждое блюдо, без блюд без продуктов.
  static List<ShoppingGroup> groupByMeal(List<Meal> meals) {
    final groups = <ShoppingGroup>[];
    for (final meal in meals) {
      final items = build([meal]);
      if (items.isEmpty) continue;
      groups.add(
        ShoppingGroup(mealId: meal.id, mealName: meal.name, items: items),
      );
    }
    return groups;
  }
}
