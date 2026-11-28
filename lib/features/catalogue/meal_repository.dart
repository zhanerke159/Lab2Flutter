import 'meal.dart';
import 'meals_result.dart';

/// Что умеет каталог. Экраны и ChangeNotifier знают только этот интерфейс.
abstract interface class MealRepository {
  /// Поиск по названию через запрос самого API.
  Future<MealsResult> search(String query);

  /// Блюда одной категории (в ответе только id, название и картинка).
  Future<MealsResult> filterByCategory(String category);

  /// Полная информация об одном блюде. Нет такого — NotFoundException.
  Future<Meal> getById(String id);

  /// Названия категорий для фильтра.
  Future<List<String>> categories();
}
