import 'dart:developer';

import 'api_exception.dart';

String requiredString(Map<String, dynamic> json, String key, String resource) {
  final value = json[key];
  if (value is String && value.isNotEmpty) return value;
  throw _bad(
    '$resource.$key: expected non-empty String, got ${value.runtimeType}',
  );
}

String? optionalString(Map<String, dynamic> json, String key, String resource) {
  final value = json[key];
  if (value == null) return null;
  if (value is String) {
    final text = value.trim();
    return text.isEmpty ? null : text;
  }
  throw _bad('$resource.$key: expected String?, got ${value.runtimeType}');
}

int requiredInt(Map<String, dynamic> json, String key, String resource) {
  final value = json[key];
  if (value is num && value == value.truncate()) return value.toInt();
  throw _bad('$resource.$key: expected integer, got ${value.runtimeType}');
}

bool requiredBool(Map<String, dynamic> json, String key, String resource) {
  final value = json[key];
  if (value is bool) return value;
  throw _bad('$resource.$key: expected bool, got ${value.runtimeType}');
}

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
  throw _bad('$resource.$key: expected ISO date, got ${value.runtimeType}');
}

BadResponseException _bad(String message) {
  log(message, name: 'json');
  return BadResponseException(message);
}
