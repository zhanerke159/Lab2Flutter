import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:the_meal_db/features/catalogue/ingredient.dart';
import 'package:the_meal_db/features/catalogue/meal.dart';
import 'package:the_meal_db/features/catalogue/meal_detail_screen.dart';
import 'package:the_meal_db/features/plan/data/fake_plan_repository.dart';
import 'package:the_meal_db/features/plan/plan_notifier.dart';

Widget _app(Meal meal) => ChangeNotifierProvider(
  create: (_) => PlanNotifier(FakePlanRepository()),
  child: MaterialApp(home: MealDetailScreen(meal: meal)),
);

void main() {
  testWidgets('shows nested ingredients and the YouTube link', (tester) async {
    await tester.pumpWidget(
      _app(
        const Meal(
          id: '1',
          name: 'Soup',
          youtubeUrl: 'https://www.youtube.com/watch?v=1',
          ingredients: [Ingredient(name: 'Water', measure: '1 l')],
        ),
      ),
    );

    expect(find.text('Water'), findsOneWidget);
    expect(find.text('1 l'), findsOneWidget);
    expect(find.text('Watch on YouTube'), findsOneWidget);
  });

  testWidgets('no link button when the meal has no links', (tester) async {
    await tester.pumpWidget(_app(const Meal(id: '1', name: 'Soup')));

    expect(find.text('Watch on YouTube'), findsNothing);
    expect(find.text('Open source'), findsNothing);
  });
}
