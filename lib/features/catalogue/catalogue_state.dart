import '../../core/api/api_exception.dart';
import 'meal.dart';

/// Что сейчас показывает экран каталога. Экран делает switch без default.
sealed class CatalogueState {
  const CatalogueState();
}

final class CatalogueLoading extends CatalogueState {
  const CatalogueLoading();
}

final class CatalogueLoaded extends CatalogueState {
  const CatalogueLoaded(this.meals, {this.isStale = false});

  final List<Meal> meals;

  /// Данные из кэша (нет сети) — экран покажет баннер.
  final bool isStale;

  bool get isEmpty => meals.isEmpty;
}

final class CatalogueFailed extends CatalogueState {
  const CatalogueFailed(this.error);

  final ApiException error;
}
