/// Все ошибки сети и сервера. Экраны делают switch без default.
sealed class ApiException implements Exception {
  const ApiException(this.message);
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// Нет интернета или таймаут.
final class NoConnectionException extends ApiException {
  const NoConnectionException([super.message = 'No connection']);
}

/// 401 — нет доступа / токен недействителен.
final class UnauthorizedException extends ApiException {
  const UnauthorizedException([super.message = 'Unauthorized']);
}

/// 404 — ничего не найдено.
final class NotFoundException extends ApiException {
  const NotFoundException([super.message = 'Not found']);
}

/// Остальные 4xx.
final class ClientException extends ApiException {
  const ClientException(this.status, [String? message])
    : super(message ?? 'Client error $status');
  final int status;
}

/// 5xx.
final class ServerException extends ApiException {
  const ServerException(this.status, [String? message])
    : super(message ?? 'Server error $status');
  final int status;
}

/// Ответ пришёл, но это не тот JSON.
final class BadResponseException extends ApiException {
  const BadResponseException([super.message = 'Bad response']);
}
