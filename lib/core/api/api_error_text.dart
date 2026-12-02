import 'api_exception.dart';

/// Короткий текст ошибки для SnackBar. switch без default: новый подкласс
/// ApiException не скомпилируется, пока его не обработают здесь.
String apiErrorText(ApiException error) => switch (error) {
  NoConnectionException() => 'No connection. Check your internet.',
  UnauthorizedException() => 'Please sign in again.',
  NotFoundException() => 'Nothing was found.',
  ClientException(:final status) => 'Request error ($status).',
  ServerException(:final status) =>
    'Server problem ($status). Try again later.',
  BadResponseException() => 'Unexpected answer from the server.',
};
