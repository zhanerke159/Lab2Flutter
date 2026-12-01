import 'package:material_ui/material_ui.dart';

import '../api/api_exception.dart';

/// Ошибка с кнопкой Retry. Общий виджет для обоих списков.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, required this.onRetry});

  final ApiException error;
  final VoidCallback onRetry;

  /// switch без default: новый подкласс ApiException не скомпилируется,
  /// пока его не обработают здесь.
  String get _message => switch (error) {
    NoConnectionException() => 'No connection. Check your internet.',
    UnauthorizedException() => 'Please sign in again.',
    NotFoundException() => 'Nothing was found.',
    ClientException(:final status) => 'Request error ($status).',
    ServerException(:final status) =>
      'Server problem ($status). Try again later.',
    BadResponseException() => 'Unexpected answer from the server.',
  };

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48),
            const SizedBox(height: 12),
            Text(_message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
