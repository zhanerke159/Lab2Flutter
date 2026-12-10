import 'package:flutter/widgets.dart';

import '../app_routes.dart';
import '../storage/token_storage.dart';

class SessionGuard {
  SessionGuard(this._storage);

  final TokenStorage _storage;
  final navigatorKey = GlobalKey<NavigatorState>();
  bool _expiring = false;

  Future<void> expire() async {
    if (_expiring) return;
    _expiring = true;
    try {
      if (await _storage.readToken() == null) return;
      await _storage.deleteToken();
      navigatorKey.currentState?.pushNamedAndRemoveUntil(
        AppRoutes.login,
        (_) => false,
      );
    } finally {
      _expiring = false;
    }
  }
}
