import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/api/api_client.dart';
import 'core/env.dart';
import 'features/catalogue/fake_meal_repository.dart';
import 'features/catalogue/file_meal_cache.dart';
import 'features/catalogue/http_meal_repository.dart';
import 'features/catalogue/meal_repository.dart';

/// Composition root: единственное место, где называются Http... и Fake...
void main() {
  final MealRepository mealRepository = Env.useFakes
      ? FakeMealRepository(delay: const Duration(milliseconds: 600))
      : HttpMealRepository(
          ApiClient.live(host: Env.host),
          // В браузере папки документов нет, поэтому кэша там нет.
          cache: kIsWeb ? null : FileMealCache(),
        );

  runApp(MealApp(mealRepository: mealRepository));
}
