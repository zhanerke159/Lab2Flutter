import 'plan_entry.dart';

/// Что умеет коллекция. Экраны и PlanNotifier знают только этот интерфейс.
abstract interface class PlanRepository {
  Future<List<PlanEntry>> getAll();
  Future<PlanEntry> getById(String id);
  Future<PlanEntry> create(PlanEntry entry);
  Future<PlanEntry> update(PlanEntry entry);
  Future<void> delete(String id);
}
