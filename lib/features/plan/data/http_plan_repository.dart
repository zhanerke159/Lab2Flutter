import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import 'plan_entry.dart';
import 'plan_repository.dart';

/// Настоящий репозиторий коллекции: MockAPI.io через ApiClient.
class HttpPlanRepository implements PlanRepository {
  HttpPlanRepository(this._api);

  final ApiClient _api;

  static const _path = '/mealplans';

  @override
  Future<List<PlanEntry>> getAll() async {
    final json = await _api.get(_path);
    if (json is! List) {
      throw const BadResponseException('PlanEntry list: expected a list');
    }
    return [for (final item in json) _parse(item)];
  }

  @override
  Future<PlanEntry> getById(String id) async {
    return _parse(await _api.get('$_path/$id'));
  }

  @override
  Future<PlanEntry> create(PlanEntry entry) async {
    return _parse(await _api.post(_path, body: entry.toJson()));
  }

  @override
  Future<PlanEntry> update(PlanEntry entry) async {
    return _parse(await _api.put('$_path/${entry.id}', body: entry.toJson()));
  }

  @override
  Future<void> delete(String id) async {
    await _api.delete('$_path/$id');
  }

  PlanEntry _parse(dynamic json) {
    if (json is! Map<String, dynamic>) {
      throw const BadResponseException('PlanEntry: expected an object');
    }
    return PlanEntry.fromJson(json);
  }
}
