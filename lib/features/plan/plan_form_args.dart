import 'data/plan_entry.dart';

/// Что передаём форме. Пусто: новая запись с нуля.
/// [entry]: редактирование. Остальное: заготовка из каталога.
class PlanFormArgs {
  const PlanFormArgs({
    this.entry,
    this.recipeId,
    this.recipeName,
    this.thumbUrl,
  });

  final PlanEntry? entry;
  final String? recipeId;
  final String? recipeName;
  final String? thumbUrl;
}
