import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/session/session_guard.dart';

import 'app.dart';
import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/storage/memory_token_storage.dart';
import 'core/storage/secure_token_storage.dart';
import 'core/storage/token_storage.dart';
import 'features/auth/auth_repository.dart';
import 'features/auth/fake_auth_repository.dart';
import 'features/auth/http_auth_repository.dart';
import 'features/catalogue/fake_meal_repository.dart';
import 'features/catalogue/file_meal_cache.dart';
import 'features/catalogue/http_meal_repository.dart';
import 'features/catalogue/meal_repository.dart';
import 'features/plan/data/fake_plan_repository.dart';
import 'features/plan/data/http_plan_repository.dart';
import 'features/plan/data/plan_repository.dart';
import 'features/profile/prefs_profile_storage.dart';
import 'features/profile/system_photo_gateway.dart';

/// Composition root: единственное место, где называются Http... и Fake...
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final TokenStorage tokenStorage = Env.useFakes
      ? MemoryTokenStorage()
      : SecureTokenStorage();
  final profileStorage = PrefsProfileStorage(
    await SharedPreferences.getInstance(),
  );
  final sessionGuard = SessionGuard(tokenStorage);
  // Читаем до runApp: первый экран и фото известны сразу (R28, R32).
  final signedIn = await tokenStorage.readToken() != null;
  final photoPath = await profileStorage.readPhotoPath();
  final username = await profileStorage.readUsername();

  final MealRepository mealRepository = Env.useFakes
      ? FakeMealRepository(delay: const Duration(milliseconds: 600))
      : HttpMealRepository(
          ApiClient.live(host: Env.host),
          // В браузере папки документов нет, поэтому кэша там нет.
          cache: kIsWeb ? null : FileMealCache(),
        );
  final PlanRepository planRepository = Env.useFakes
      ? FakePlanRepository(delay: const Duration(milliseconds: 600))
      : HttpPlanRepository(
          ApiClient.live(
            host: Env.planHost,
            store: tokenStorage,
            onUnauthorized: () => unawaited(sessionGuard.expire()),
          ),
        );
  final AuthRepository authRepository = Env.useFakes
      ? FakeAuthRepository()
      : HttpAuthRepository(ApiClient.live(host: Env.authHost));

  runApp(
    MealApp(
      navigatorKey: sessionGuard.navigatorKey,
      mealRepository: mealRepository,
      planRepository: planRepository,
      authRepository: authRepository,
      tokenStorage: tokenStorage,
      photoGateway: SystemPhotoGateway(),
      profileStorage: profileStorage,
      signedIn: signedIn,
      photoPath: photoPath,
      username: username,
    ),
  );
}
