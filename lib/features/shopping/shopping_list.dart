import '../catalogue/meal.dart';

/// Одна строка списка: продукт и все его количества из разных блюд.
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

abstract final class ShoppingList {
  /// Собирает продукты из рецептов, склеивая одинаковые.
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
}
