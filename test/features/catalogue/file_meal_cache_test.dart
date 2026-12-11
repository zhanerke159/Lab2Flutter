import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:the_meal_db/features/catalogue/file_meal_cache.dart';
import 'package:the_meal_db/features/catalogue/ingredient.dart';
import 'package:the_meal_db/features/catalogue/meal.dart';

Future<Directory> _tempDir() async {
  final dir = await Directory.systemTemp.createTemp('meal_cache_test');
  addTearDown(() => dir.delete(recursive: true));
  return dir;
}

void main() {
  test('write then read gives back the same meals', () async {
    final dir = await _tempDir();
    final cache = FileMealCache(directory: () async => dir);
    const meals = [
      Meal(
        id: '1',
        name: 'Soup',
        ingredients: [Ingredient(name: 'Water', measure: '1 l')],
      ),
    ];
    await cache.write('soup', meals);

    // Новый объект читает тот же файл: данные пережили «перезапуск».
    final reopened = FileMealCache(directory: () async => dir);
    expect(await reopened.read('soup'), meals);
  });

  test('no file or unknown key -> null', () async {
    final dir = await _tempDir();
    final cache = FileMealCache(directory: () async => dir);
    expect(await cache.read('soup'), isNull);
    await cache.write('soup', const [Meal(id: '1', name: 'Soup')]);
    expect(await cache.read('pizza'), isNull);
  });

  test('a corrupt file is treated as empty, not a crash', () async {
    final dir = await _tempDir();
    await File('${dir.path}/meals_cache.json').writeAsString('{not json');
    final cache = FileMealCache(directory: () async => dir);
    expect(await cache.read('soup'), isNull);
  });
}
