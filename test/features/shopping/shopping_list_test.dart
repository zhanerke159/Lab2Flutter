import 'package:flutter_test/flutter_test.dart';
import 'package:the_meal_db/features/catalogue/ingredient.dart';
import 'package:the_meal_db/features/catalogue/meal.dart';
import 'package:the_meal_db/features/shopping/shopping_list.dart';

Meal _meal(String id, List<Ingredient> ingredients) => Meal(
  id: id,
  name: 'Meal $id',
  category: 'Test',
  area: 'Test',
  instructions: '',
  ingredients: ingredients,
);

void main() {
  test('merges the same ingredient and joins measures', () {
    final items = ShoppingList.build([
      _meal('1', [const Ingredient(name: 'Onion', measure: '2')]),
      _meal('2', [const Ingredient(name: ' onion ', measure: '1 sliced')]),
    ]);
    expect(items, hasLength(1));
    expect(items.single.name, 'Onion');
    expect(items.single.amount, '2 + 1 sliced');
  });

  test('sorts by name and skips empty names', () {
    final items = ShoppingList.build([
      _meal('1', [
        const Ingredient(name: 'Salt'),
        const Ingredient(name: ''),
        const Ingredient(name: 'Beef', measure: '500 g'),
      ]),
    ]);
    expect(items.map((i) => i.name), ['Beef', 'Salt']);
    expect(items.last.amount, '');
  });

  test('empty list of meals gives empty list', () {
    expect(ShoppingList.build(const []), isEmpty);
  });
}
