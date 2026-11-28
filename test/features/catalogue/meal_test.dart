import 'package:flutter_test/flutter_test.dart';
import 'package:the_meal_db/core/api/api_exception.dart';
import 'package:the_meal_db/features/catalogue/ingredient.dart';
import 'package:the_meal_db/features/catalogue/meal.dart';

Map<String, dynamic> _json() => {
  'idMeal': '52795',
  'strMeal': 'Chicken Handi',
  'strCategory': 'Chicken',
  'strArea': 'India',
  'strInstructions': 'Cook it.',
  'strMealThumb': 'https://example.com/a.jpg',
  'strYoutube': 'https://youtube.com/watch?v=1',
  'strSource': null,
  'strTags': 'Curry, Spicy',
  'strIngredient1': 'Chicken',
  'strMeasure1': '1.2 kg',
  'strIngredient2': 'Onion',
  'strMeasure2': '5 thinly sliced',
  'strIngredient3': '',
  'strMeasure3': ' ',
};

void main() {
  group('Meal.fromJson', () {
    test('valid object: fields and nested ingredients', () {
      final meal = Meal.fromJson(_json());
      expect(meal.id, '52795');
      expect(meal.name, 'Chicken Handi');
      expect(meal.sourceUrl, isNull);
      expect(meal.ingredients, const [
        Ingredient(name: 'Chicken', measure: '1.2 kg'),
        Ingredient(name: 'Onion', measure: '5 thinly sliced'),
      ]);
    });

    test('wrong type -> BadResponseException with resource and field', () {
      final json = _json()..['idMeal'] = 52795;
      expect(
        () => Meal.fromJson(json),
        throwsA(
          isA<BadResponseException>().having(
            (e) => e.message,
            'message',
            contains('Meal.idMeal'),
          ),
        ),
      );
    });

    test('nullable fields may be absent', () {
      final meal = Meal.fromJson({'idMeal': '1', 'strMeal': 'Soup'});
      expect(meal.category, isNull);
      expect(meal.ingredients, isEmpty);
    });

    test('toJson -> fromJson round-trips', () {
      final meal = Meal.fromJson(_json());
      expect(Meal.fromJson(meal.toJson()), meal);
    });
  });

  group('Ingredient.fromJson', () {
    test('wrong type -> BadResponseException', () {
      expect(
        () => Ingredient.fromJson({'name': 5}),
        throwsA(isA<BadResponseException>()),
      );
    });
  });

  test('tagList splits tags', () {
    expect(Meal.fromJson(_json()).tagList, ['Curry', 'Spicy']);
  });

  test('copyWith changes only the given field', () {
    final meal = Meal.fromJson(_json());
    final copy = meal.copyWith(name: 'Other');
    expect(copy.name, 'Other');
    expect(copy.id, meal.id);
  });
}
