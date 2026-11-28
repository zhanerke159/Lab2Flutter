import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'catalogue_state.dart';
import 'meal_repository.dart';

/// Состояние списка блюд. Без BuildContext, SnackBar и Navigator:
/// только данные и состояние, всё остальное делает экран.
class CatalogueNotifier extends ChangeNotifier {
  CatalogueNotifier(this._repository, {String initialQuery = ''})
    : _query = initialQuery;

  final MealRepository _repository;

  String _query;
  CatalogueState _state = const CatalogueLoading();
  int _requestId = 0;
  bool _disposed = false;

  CatalogueState get state => _state;
  String get query => _query;

  /// Первая загрузка.
  Future<void> load() => _run();

  /// Новый поисковый запрос (экран вызывает на Done или после debounce).
  Future<void> search(String query) {
    _query = query.trim();
    return _run();
  }

  /// Повтор после ошибки: показывает загрузку.
  Future<void> retry() => _run();

  /// Pull-to-refresh: старый список остаётся на экране, пока идёт запрос.
  Future<void> refresh() => _run(showLoading: false);

  Future<void> _run({bool showLoading = true}) async {
    final id = ++_requestId;
    if (showLoading) {
      _state = const CatalogueLoading();
      _notify();
    }
    try {
      final result = await _repository.search(_query);
      if (_isOutdated(id)) return;
      _state = CatalogueLoaded(result.meals, isStale: result.isStale);
    } on ApiException catch (error) {
      if (_isOutdated(id)) return;
      _state = CatalogueFailed(error);
    }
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
