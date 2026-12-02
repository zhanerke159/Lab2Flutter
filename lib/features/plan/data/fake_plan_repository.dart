import '../../../core/api/api_exception.dart';
import 'plan_entry.dart';
import 'plan_repository.dart';

/// Репозиторий для защиты и тестов: без сети, данные в памяти.
/// Может упасть по требованию: задай [failure].
class FakePlanRepository implements PlanRepository {
  FakePlanRepository({
    List<PlanEntry>? initial,
    this.failure,
    this.delay = Duration.zero,
  }) : _items = List.of(initial ?? _seed);

  final List<PlanEntry> _items;

  /// Если задано, каждый метод бросит это исключение.
  ApiException? failure;

  /// Искусственная задержка, чтобы увидеть состояние загрузки.
  Duration delay;

  int _nextId = 100;

  static final List<PlanEntry> _seed = [
    PlanEntry(
      id: '1',
      recipeId: '52772',
      recipeName: 'Teriyaki Chicken Casserole',
      day: DateTime.utc(2026, 12, 3, 12),
      mealType: 'dinner',
      servings: 2,
      done: false,
    ),
    PlanEntry(
      id: '2',
      recipeId: '52771',
      recipeName: 'Spicy Arrabiata Penne',
      day: DateTime.utc(2026, 12, 4, 12),
      mealType: 'lunch',
      servings: 1,
      done: false,
      notes: 'less chili',
    ),
    PlanEntry(
      id: '3',
      recipeId: '52959',
      recipeName: 'Baked salmon with fennel',
      day: DateTime.utc(2026, 11, 28, 12),
      mealType: 'dinner',
      servings: 4,
      done: true,
    ),
  ];

  Future<void> _guard() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    final error = failure;
    if (error != null) throw error;
  }

  @override
  Future<List<PlanEntry>> getAll() async {
    await _guard();
    return List.unmodifiable(_items);
  }

  @override
  Future<PlanEntry> getById(String id) async {
    await _guard();
    for (final entry in _items) {
      if (entry.id == id) return entry;
    }
    throw const NotFoundException('Plan entry not found');
  }

  @override
  Future<PlanEntry> create(PlanEntry entry) async {
    await _guard();
    final saved = entry.copyWith(id: '${_nextId++}');
    _items.add(saved);
    return saved;
  }

  @override
  Future<PlanEntry> update(PlanEntry entry) async {
    await _guard();
    final index = _items.indexWhere((e) => e.id == entry.id);
    if (index == -1) throw const NotFoundException('Plan entry not found');
    _items[index] = entry;
    return entry;
  }

  @override
  Future<void> delete(String id) async {
    await _guard();
    _items.removeWhere((e) => e.id == id);
  }
}
