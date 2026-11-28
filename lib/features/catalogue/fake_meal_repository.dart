import '../../core/api/api_exception.dart';
import 'ingredient.dart';
import 'meal.dart';
import 'meal_repository.dart';
import 'meals_result.dart';

/// Репозиторий для защиты и тестов: без сети, всегда одни и те же данные.
/// Может упасть по требованию: задай [failure].
class FakeMealRepository implements MealRepository {
  FakeMealRepository({this.failure, this.delay = Duration.zero});

  /// Если задано — каждый метод бросит это исключение.
  ApiException? failure;

  /// Искусственная задержка, чтобы увидеть состояние загрузки.
  Duration delay;

  static const _meals = [
    Meal(
      id: '1',
      name: 'Chicken Handi',
      category: 'Chicken',
      area: 'India',
      instructions: 'Cook the chicken with spices.',
      tags: 'Curry,Spicy',
      youtubeUrl: 'https://www.youtube.com/watch?v=IO0issT0Rmc',
      ingredients: [
        Ingredient(name: 'Chicken', measure: '1.2 kg'),
        Ingredient(name: 'Onion', measure: '5 sliced'),
      ],
    ),
    Meal(
      id: '2',
      name: 'Beef Stroganoff',
      category: 'Beef',
      area: 'Russian',
      instructions: 'Fry the beef, add sour cream.',
      ingredients: [Ingredient(name: 'Beef', measure: '500 g')],
    ),
    Meal(
      id: '3',
      name: 'Salmon Teriyaki',
      category: 'Seafood',
      area: 'Japanese',
      instructions: 'Glaze the salmon.',
      ingredients: [Ingredient(name: 'Salmon', measure: '2 fillets')],
    ),
    Meal(
      id: '4',
      name: 'Chicken Alfredo',
      category: 'Chicken',
      area: 'Italian',
      instructions: 'Mix pasta and sauce.',
      ingredients: [Ingredient(name: 'Pasta', measure: '300 g')],
    ),
  ];

  @override
  Future<MealsResult> search(String query) async {
    await _guard();
    final q = query.toLowerCase();
    return MealsResult(
      _meals.where((m) => m.name.toLowerCase().contains(q)).toList(),
    );
  }

  @override
  Future<MealsResult> filterByCategory(String category) async {
    await _guard();
    return MealsResult(_meals.where((m) => m.category == category).toList());
  }

  @override
  Future<Meal> getById(String id) async {
    await _guard();
    for (final meal in _meals) {
      if (meal.id == id) return meal;
    }
    throw const NotFoundException('Meal not found');
  }

  @override
  Future<List<String>> categories() async {
    await _guard();
    return {for (final m in _meals) ?m.category}.toList();
  }

  Future<void> _guard() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    final error = failure;
    if (error != null) throw error;
  }
}
