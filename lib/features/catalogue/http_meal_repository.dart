import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../../core/api/json_reader.dart';
import 'meal.dart';
import 'meal_cache.dart';
import 'meal_repository.dart';
import 'meals_result.dart';

/// Настоящий репозиторий: ходит в TheMealDB через ApiClient.
/// Если задан [cache], последний удачный поиск запоминается и
/// показывается, когда сети нет.
class HttpMealRepository implements MealRepository {
  HttpMealRepository(this._api, {this.cache});

  final ApiClient _api;
  final MealCache? cache;

  static const _base = '/api/json/v1/1';

  @override
  Future<MealsResult> search(String query) async {
    final key = query.trim().toLowerCase();
    try {
      final json = await _api.get('$_base/search.php', query: {'s': query});
      final meals = _parseMeals(json);
      await cache?.write(key, meals);
      return MealsResult(meals);
    } on NoConnectionException {
      // Только отсутствие сети подменяется кэшем: 404 или 500 — настоящие ошибки.
      final cached = await cache?.read(key);
      if (cached == null) rethrow;
      return MealsResult(cached, isStale: true);
    }
  }

  @override
  Future<MealsResult> filterByCategory(String category) async {
    final json = await _api.get('$_base/filter.php', query: {'c': category});
    return MealsResult(_parseMeals(json));
  }

  @override
  Future<Meal> getById(String id) async {
    final json = await _api.get('$_base/lookup.php', query: {'i': id});
    final meals = _parseMeals(json);
    if (meals.isEmpty) throw const NotFoundException('Meal not found');
    return meals.first;
  }

  @override
  Future<List<String>> categories() async {
    final json = await _api.get('$_base/list.php', query: {'c': 'list'});
    return [
      for (final item in _items(json))
        requiredString(item, 'strCategory', 'Category'),
    ];
  }

  List<Meal> _parseMeals(dynamic json) => [
    for (final item in _items(json)) Meal.fromJson(item),
  ];

  /// У TheMealDB пустой результат — это {"meals": null}, а не ошибка.
  List<Map<String, dynamic>> _items(dynamic json) {
    if (json is! Map<String, dynamic>) {
      throw const BadResponseException('Meals response: expected an object');
    }
    final list = json['meals'];
    if (list == null) return const [];
    if (list is! List) {
      throw const BadResponseException('Meals.meals: expected a list');
    }
    return [
      for (final item in list)
        if (item is Map<String, dynamic>)
          item
        else
          throw const BadResponseException('Meals.meals[]: expected an object'),
    ];
  }
}
