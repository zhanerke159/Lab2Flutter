import 'package:flutter/foundation.dart';

import 'data/plan_entry.dart';
import 'data/plan_repository.dart';

class PlanModel extends ChangeNotifier {
  PlanModel(this._repository);

  final PlanRepository _repository;

  List<PlanEntry> _items = const [];
  bool _loading = false;
  bool _busy = false;
  Object? _error;
  bool _disposed = false;

  List<PlanEntry> get items => List.unmodifiable(_items);
  bool get loading => _loading;
  bool get busy => _busy;
  Object? get error => _error;
  bool get isEmpty => !_loading && _error == null && _items.isEmpty;
  int get doneCount => _items.where((e) => e.done).length;

  Future<void> load() async {
    _loading = true;
    _error = null;
    _notify();
    try {
      final list = await _repository.getAll();
      _items = [...list]..sort((a, b) => a.day.compareTo(b.day));
    } catch (e) {
      _error = e;
    } finally {
      _loading = false;
      _notify();
    }
  }

  Future<PlanEntry> save(PlanEntry entry) async {
    _busy = true;
    _notify();
    try {
      final saved = entry.id.isEmpty
          ? await _repository.create(entry)
          : await _repository.update(entry);
      final index = _items.indexWhere((e) => e.id == saved.id);
      final next = [..._items];
      if (index == -1) {
        next.add(saved);
      } else {
        next[index] = saved;
      }
      next.sort((a, b) => a.day.compareTo(b.day));
      _items = next;
      return saved;
    } finally {
      _busy = false;
      _notify();
    }
  }

  Future<void> remove(String id) async {
    _busy = true;
    _notify();
    try {
      await _repository.delete(id);
      _items = _items.where((e) => e.id != id).toList();
    } finally {
      _busy = false;
      _notify();
    }
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
