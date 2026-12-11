import 'package:flutter/foundation.dart';

import '../../core/storage/token_storage.dart';
import 'auth_repository.dart';

/// Вход и выход. Без BuildContext: экран сам решает, куда идти дальше.
class AuthNotifier extends ChangeNotifier {
  AuthNotifier(this._repository, this._storage);

  final AuthRepository _repository;
  final TokenStorage _storage;

  bool _busy = false;
  bool _disposed = false;

  bool get busy => _busy;

  /// Ошибку ApiException получает экран. Второй вызов во время запроса
  /// игнорируется: двойной тап отправит один запрос.
  Future<void> signIn(String username, String password) async {
    if (_busy) return;
    _busy = true;
    _notify();
    try {
      final token = await _repository.signIn(username, password);
      await _storage.writeToken(token);
    } finally {
      _busy = false;
      _notify();
    }
  }

  Future<void> signOut() => _storage.deleteToken();

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
