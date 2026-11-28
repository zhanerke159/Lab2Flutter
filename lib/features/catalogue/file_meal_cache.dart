import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../core/api/api_exception.dart';
import 'meal.dart';
import 'meal_cache.dart';

/// Кэш в файле meals_cache.json в папке документов приложения
/// (не во временной: временную система может очистить).
class FileMealCache implements MealCache {
  FileMealCache({Future<Directory> Function()? directory})
    : _directory = directory ?? getApplicationDocumentsDirectory;

  final Future<Directory> Function() _directory;

  static const _fileName = 'meals_cache.json';

  Future<File> _file() async {
    final dir = await _directory();
    return File('${dir.path}/$_fileName');
  }

  /// Весь файл как словарь «запрос -> список». Битый файл считаем пустым.
  Future<Map<String, dynamic>> _readAll() async {
    final file = await _file();
    if (!await file.exists()) return {};
    try {
      final decoded = jsonDecode(await file.readAsString());
      return decoded is Map<String, dynamic> ? decoded : {};
    } on FormatException catch (error) {
      log('cache file is corrupt: $error', name: 'cache');
      return {};
    }
  }

  @override
  Future<List<Meal>?> read(String key) async {
    final list = (await _readAll())[key];
    if (list is! List) return null;
    try {
      return [
        for (final item in list)
          if (item is Map<String, dynamic>) Meal.fromJson(item),
      ];
    } on ApiException catch (error) {
      log('cache entry is broken: $error', name: 'cache');
      return null;
    }
  }

  @override
  Future<void> write(String key, List<Meal> meals) async {
    try {
      final all = await _readAll();
      all[key] = [for (final meal in meals) meal.toJson()];
      final file = await _file();
      await file.writeAsString(jsonEncode(all));
    } on FileSystemException catch (error) {
      // Кэш — удобство: если записать не вышло, поиск всё равно работает.
      log('cache write failed: $error', name: 'cache');
    }
  }
}
