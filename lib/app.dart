import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/app_routes.dart';
import 'core/storage/token_storage.dart';
import 'features/about/about_screen.dart';
import 'features/auth/auth_notifier.dart';
import 'features/auth/auth_repository.dart';
import 'features/auth/login_screen.dart';
import 'features/catalogue/catalogue_notifier.dart';
import 'features/catalogue/meal.dart';
import 'features/catalogue/meal_detail_screen.dart';
import 'features/catalogue/meal_repository.dart';
import 'features/home/home_screen.dart';
import 'features/plan/data/plan_entry.dart';
import 'features/plan/data/plan_repository.dart';
import 'features/plan/plan_form_args.dart';
import 'features/plan/plan_form_screen.dart';
import 'features/plan/plan_notifier.dart';
import 'features/profile/photo_gateway.dart';
import 'features/profile/profile_notifier.dart';
import 'features/profile/profile_storage.dart';
import 'features/shopping/shopping_screen.dart';

class MealApp extends StatelessWidget {
  const MealApp({
    super.key,
    required this.mealRepository,
    required this.planRepository,
    required this.authRepository,
    required this.tokenStorage,
    required this.photoGateway,
    required this.profileStorage,
    required this.signedIn,
    required this.photoPath,
    this.username,
    this.navigatorKey,
  });

  final MealRepository mealRepository;
  final PlanRepository planRepository;
  final AuthRepository authRepository;
  final TokenStorage tokenStorage;
  final PhotoGateway photoGateway;
  final ProfileStorage profileStorage;

  /// Есть ли сохранённый токен: от этого зависит первый экран (R28).
  final bool signedIn;
  final String? photoPath;
  final String? username;
  final GlobalKey<NavigatorState>? navigatorKey;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<MealRepository>.value(value: mealRepository),
        ChangeNotifierProvider(
          create: (_) {
            final notifier = CatalogueNotifier(mealRepository);
            unawaited(notifier.load());
            return notifier;
          },
        ),
        ChangeNotifierProvider(
          create: (_) {
            final notifier = PlanNotifier(planRepository);
            unawaited(notifier.load());
            return notifier;
          },
        ),
        ChangeNotifierProvider(
          create: (_) => AuthNotifier(authRepository, tokenStorage),
        ),
        ChangeNotifierProvider(
          create: (_) => ProfileNotifier(
            photoGateway,
            profileStorage,
            photoPath: photoPath,
            username: username,
          ),
        ),
      ],
      child: MaterialApp(
        navigatorKey: navigatorKey,
        title: 'Meal Planner',
        theme: ThemeData(colorSchemeSeed: Colors.orange, useMaterial3: true),
        initialRoute: signedIn ? AppRoutes.catalogue : AppRoutes.login,
        onGenerateInitialRoutes: _initialRoutes,
        onGenerateRoute: _onGenerateRoute,
      ),
    );
  }

  /// Только один начальный маршрут. Стандартное поведение для '/login'
  /// положило бы под экран входа ещё и '/', и кнопка назад вела бы в приложение.
  List<Route<dynamic>> _initialRoutes(String name) {
    final route = _onGenerateRoute(RouteSettings(name: name));
    return [?route];
  }

  Route<dynamic>? _onGenerateRoute(RouteSettings settings) {
    final args = settings.arguments;
    return switch (settings.name) {
      AppRoutes.catalogue => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => const HomeScreen(),
      ),
      AppRoutes.login => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => const LoginScreen(),
      ),
      AppRoutes.detail when args is Meal => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => MealDetailScreen(meal: args),
      ),
      AppRoutes.planForm => MaterialPageRoute<PlanEntry>(
        settings: settings,
        builder: (_) => PlanFormScreen(
          args: args is PlanFormArgs ? args : const PlanFormArgs(),
        ),
      ),
      AppRoutes.about => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => const AboutScreen(),
      ),
      AppRoutes.shopping => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => const ShoppingScreen(),
      ),
      _ => null,
    };
  }
}
