import 'plan_entry.dart';
import 'plan_repository.dart';

class FakePlanRepository implements PlanRepository {
  FakePlanRepository({
    List<PlanEntry>? initial,
    this.delay = Duration.zero,
    this.error,
  }) : _items = List.of(initial ?? _seed);

  final List<PlanEntry> _items;
  final Duration delay;
  Object? error;
  int _nextId = 100;

  static final List<PlanEntry> _seed = [
    PlanEntry(
      id: '1',
      recipeId: '52772',
      recipeName: 'Teriyaki Chicken Casserole',
      day: DateTime.utc(2026, 12, 3),
      mealType: 'dinner',
      servings: 2,
      done: false,
    ),
    PlanEntry(
      id: '2',
      recipeId: '52771',
      recipeName: 'Spicy Arrabiata Penne',
      day: DateTime.utc(2026, 12, 4),
      mealType: 'lunch',
      servings: 1,
      done: false,
      notes: 'less chili',
    ),
    PlanEntry(
      id: '3',
      recipeId: '52959',
      recipeName: 'Baked salmon with fennel',
      day: DateTime.utc(2026, 11, 28),
      mealType: 'dinner',
      servings: 4,
      done: true,
    ),
  ];

  Future<void> _gate() async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    final failure = error;
    if (failure != null) {
      throw failure;
    }
  }

  @override
  Future<List<PlanEntry>> getAll() async {
    await _gate();
    return List.unmodifiable(_items);
  }

  @override
  Future<PlanEntry> getById(String id) async {
    await _gate();
    return _items.firstWhere(
          (e) => e.id == id,
      orElse: () => throw Exception('Plan entry $id not found'),
    );
  }

  @override
  Future<PlanEntry> create(PlanEntry entry) async {
    await _gate();
    final saved = entry.copyWith(id: '${_nextId++}');
    _items.add(saved);
    return saved;
  }

  @override
  Future<PlanEntry> update(PlanEntry entry) async {
    await _gate();
    final index = _items.indexWhere((e) => e.id == entry.id);
    if (index == -1) {
      throw Exception('Plan entry ${entry.id} not found');
    }
    _items[index] = entry;
    return entry;
  }

  @override
  Future<void> delete(String id) async {
    await _gate();
    _items.removeWhere((e) => e.id == id);
  }
}
