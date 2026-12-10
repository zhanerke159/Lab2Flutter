import 'data/plan_entry.dart';
import 'data/plan_status.dart';

class MealPlanSummary {
  const MealPlanSummary({required this.total, required this.done, this.next});

  factory MealPlanSummary.forMeal(
    String mealId,
    Iterable<PlanEntry> entries, {
    DateTime? now,
  }) {
    final moment = now ?? DateTime.now();
    final mine = entries.where((e) => e.recipeId == mealId).toList();
    final upcoming = mine.where((e) {
      final status = e.statusOn(moment);
      return status == PlanStatus.today || status == PlanStatus.upcoming;
    }).toList()..sort((a, b) => a.day.compareTo(b.day));
    return MealPlanSummary(
      total: mine.length,
      done: mine.where((e) => e.done).length,
      next: upcoming.isEmpty ? null : upcoming.first.day,
    );
  }

  static const empty = MealPlanSummary(total: 0, done: 0);

  final int total;
  final int done;
  final DateTime? next;

  bool get isEmpty => total == 0;

  String? get nextLabel => next == null ? null : PlanEntry.formatDay(next!);

  @override
  bool operator ==(Object other) {
    return other is MealPlanSummary &&
        other.total == total &&
        other.done == done &&
        other.next == next;
  }

  @override
  int get hashCode => Object.hash(total, done, next);
}
