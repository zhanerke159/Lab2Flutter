import 'photo_result.dart';
import 'photo_source.dart';

/// Всё, что связано с камерой, разрешениями и файлами. Остальной код
/// не знает про плагины.
abstract interface class PhotoGateway {
  Future<PhotoResult> pick(PhotoSource source);

  /// Удаляет старый файл фото. Ошибка удаления не критична.
  Future<void> discard(String path);

  /// Открывает настройки приложения. Результат: открылись ли.
  Future<bool> openSettings();
}
