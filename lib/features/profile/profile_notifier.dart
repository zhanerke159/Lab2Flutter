import 'package:flutter/foundation.dart';

import 'photo_gateway.dart';
import 'photo_outcome.dart';
import 'photo_source.dart';
import 'profile_storage.dart';

/// Фото профиля. Диалоги и настройки показывает экран, здесь только данные.
class ProfileNotifier extends ChangeNotifier {
  ProfileNotifier(this._gateway, this._storage, {String? photoPath})
    : _photoPath = photoPath;

  final PhotoGateway _gateway;
  final ProfileStorage _storage;

  String? _photoPath;
  bool _busy = false;
  bool _disposed = false;

  String? get photoPath => _photoPath;
  bool get busy => _busy;

  /// Второй вызов во время выбора игнорируется (двойной тап).
  Future<PhotoOutcome> change(PhotoSource source) async {
    if (_busy) return PhotoOutcome.cancelled;
    _busy = true;
    _notify();
    try {
      final result = await _gateway.pick(source);
      final path = result.path;
      if (result.outcome == PhotoOutcome.picked && path != null) {
        final old = _photoPath;
        await _storage.writePhotoPath(path);
        _photoPath = path;
        if (old != null && old != path) await _gateway.discard(old);
      }
      return result.outcome;
    } finally {
      _busy = false;
      _notify();
    }
  }

  Future<bool> openSettings() => _gateway.openSettings();

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}