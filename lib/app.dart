import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/app_routes.dart';
import 'features/catalogue/catalogue_notifier.dart';
import 'features/catalogue/catalogue_screen.dart';
import 'features/catalogue/meal.dart';
import 'features/catalogue/meal_detail_screen.dart';
import 'features/catalogue/meal_repository.dart';

class MealApp extends StatelessWidget {
  const MealApp({super.key, required this.mealRepository});

  final MealRepository mealRepository;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) {
        final notifier = CatalogueNotifier(mealRepository);
        unawaited(notifier.load());
        return notifier;
      },
      child: MaterialApp(
        title: 'Meal Planner',
        theme: ThemeData(colorSchemeSeed: Colors.orange, useMaterial3: true),
        initialRoute: AppRoutes.catalogue,
        onGenerateRoute: _onGenerateRoute,
      ),
    );
  }

  Route<dynamic>? _onGenerateRoute(RouteSettings settings) {
    final args = settings.arguments;
    return switch (settings.name) {
      AppRoutes.catalogue => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => const CatalogueScreen(),
      ),
      AppRoutes.detail when args is Meal => MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => MealDetailScreen(meal: args),
      ),
      _ => null,
    };
  }
}
