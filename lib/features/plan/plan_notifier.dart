import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'data/plan_entry.dart';
import 'data/plan_repository.dart';
import 'plan_state.dart';
import 'meal_plan_summary.dart';

/// Состояние плана питания. Без BuildContext, SnackBar и Navigator:
/// только данные и состояние, всё остальное делает экран.
class PlanNotifier extends ChangeNotifier {
  PlanNotifier(this._repository);

  final PlanRepository _repository;

  PlanState _state = const PlanLoading();
  int _requestId = 0;
  int _inFlight = 0;
  bool _disposed = false;

  PlanState get state => _state;

  /// true, пока идёт сохранение или удаление: кнопки на это время выключены.
  bool get busy => _inFlight > 0;

  int get doneCount => switch (_state) {
    PlanLoaded(:final doneCount) => doneCount,
    _ => 0,
  };
  MealPlanSummary summaryFor(String mealId) => switch (_state) {
    PlanLoaded(:final entries) => MealPlanSummary.forMeal(mealId, entries),
    _ => MealPlanSummary.empty,
  };

  Future<void> load() => _run();

  Future<void> retry() => _run();

  /// Pull-to-refresh: старый список остаётся на экране, пока идёт запрос.
  Future<void> refresh() => _run(showLoading: false);

  Future<void> _run({bool showLoading = true}) async {
    final id = ++_requestId;
    if (showLoading) {
      _state = const PlanLoading();
      _notify();
    }
    try {
      final list = await _repository.getAll();
      if (_isOutdated(id)) return;
      _state = PlanLoaded(_sorted(list));
    } on ApiException catch (error) {
      if (_isOutdated(id)) return;
      _state = PlanFailed(error);
    }
    _notify();
  }

  /// Создаёт запись (id пустой) или обновляет. Список меняется только после
  /// ответа сервера. Ошибку ApiException получает вызывающий экран.
  Future<PlanEntry> save(PlanEntry entry) async {
    _setInFlight(1);
    try {
      final saved = entry.id.isEmpty
          ? await _repository.create(entry)
          : await _repository.update(entry);
      _put(saved);
      return saved;
    } finally {
      _setInFlight(-1);
    }
  }

  /// Удаляет запись и убирает её из списка только после ответа сервера.
  Future<void> remove(String id) async {
    _setInFlight(1);
    try {
      await _repository.delete(id);
      final current = _state;
      if (current is PlanLoaded) {
        _state = PlanLoaded(current.entries.where((e) => e.id != id).toList());
      }
    } finally {
      _setInFlight(-1);
    }
  }

  void _put(PlanEntry saved) {
    final current = _state;
    if (current is! PlanLoaded) return;
    final next = [...current.entries];
    final index = next.indexWhere((e) => e.id == saved.id);
    if (index == -1) {
      next.add(saved);
    } else {
      next[index] = saved;
    }
    _state = PlanLoaded(_sorted(next));
  }

  static List<PlanEntry> _sorted(List<PlanEntry> list) =>
      [...list]..sort((a, b) => a.day.compareTo(b.day));

  void _setInFlight(int delta) {
    _inFlight += delta;
    _notify();
  }

  /// Ответ устарел: пришёл более новый запрос или экран закрыт.
  bool _isOutdated(int id) => _disposed || id != _requestId;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
