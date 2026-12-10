import 'api_exception.dart';

String apiErrorText(ApiException error) => switch (error) {
  NoConnectionException() => 'No connection. Check your internet.',
  UnauthorizedException() => 'Your session has ended. Please sign in again.',
  NotFoundException() => 'This item is gone. Go back and refresh the list.',
  ClientException(:final status) => 'Request error ($status).',
  ServerException(:final status) =>
    'Server problem ($status). Try again later.',
  BadResponseException() => 'Unexpected answer from the server.',
};
