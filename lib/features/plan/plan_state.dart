import '../../core/api/api_exception.dart';
import 'data/plan_entry.dart';

/// Что сейчас показывает экран плана. Экран делает switch без default.
sealed class PlanState {
  const PlanState();
}

final class PlanLoading extends PlanState {
  const PlanLoading();
}

final class PlanLoaded extends PlanState {
  const PlanLoaded(this.entries);

  final List<PlanEntry> entries;

  bool get isEmpty => entries.isEmpty;

  /// Производное значение (R16): сколько приёмов пищи уже выполнено.
  int get doneCount => entries.where((e) => e.done).length;
}

final class PlanFailed extends PlanState {
  const PlanFailed(this.error);

  final ApiException error;
}
