import 'api_exception.dart';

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
