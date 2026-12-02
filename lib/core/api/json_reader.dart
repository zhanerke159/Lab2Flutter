import 'api_exception.dart';
///	Помогает безопасно читать значения из JSON и проверять их типы.
/// Обязательная строка. Неверный тип или пусто -> BadResponseException
/// с именем ресурса и поля.
String requiredString(Map<String, dynamic> json, String key, String resource) {
  final value = json[key];
  if (value is String && value.isNotEmpty) return value;
  throw BadResponseException(
    '$resource.$key: expected non-empty String, got ${value.runtimeType}',
  );
}

/// Необязательная строка: null и "" дают null, не-строка — ошибку.
String? optionalString(Map<String, dynamic> json, String key, String resource) {
  final value = json[key];
  if (value == null) return null;
  if (value is String) {
    final text = value.trim();
    return text.isEmpty ? null : text;
  }
  throw BadResponseException(
    '$resource.$key: expected String?, got ${value.runtimeType}',
  );
}

/// Обязательное целое. Число читаем как num (2 и 2.0), храним int.
int requiredInt(Map<String, dynamic> json, String key, String resource) {
  final value = json[key];
  if (value is num && value == value.truncate()) return value.toInt();
  throw BadResponseException(
    '$resource.$key: expected integer, got ${value.runtimeType}',
  );
}

/// Обязательное true/false.
bool requiredBool(Map<String, dynamic> json, String key, String resource) {
  final value = json[key];
  if (value is bool) return value;
  throw BadResponseException(
    '$resource.$key: expected bool, got ${value.runtimeType}',
  );
}

/// Обязательная дата в формате ISO 8601.
DateTime requiredDateTime(
  Map<String, dynamic> json,
  String key,
  String resource,
) {
  final value = json[key];
  if (value is String) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) return parsed;
  }
  throw BadResponseException(
    '$resource.$key: expected ISO date, got ${value.runtimeType}',
  );
}
