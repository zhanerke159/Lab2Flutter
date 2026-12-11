import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:the_meal_db/features/catalogue/add_to_plan_button.dart';
import 'package:the_meal_db/features/catalogue/meal.dart';
import 'package:the_meal_db/features/plan/data/plan_entry.dart';
import 'package:the_meal_db/features/plan/plan_form_args.dart';

void main() {
  testWidgets('opens the plan form with the meal prefilled', (tester) async {
    Object? received;
    await tester.pumpWidget(
      MaterialApp(
        onGenerateRoute: (settings) {
          if (settings.name == '/plan/form') {
            received = settings.arguments;
            return MaterialPageRoute<PlanEntry>(
              builder: (_) => const Scaffold(body: Text('form')),
            );
          }
          return MaterialPageRoute<void>(
            builder: (_) => const Scaffold(
              body: AddToPlanButton(
                meal: Meal(
                  id: '52855',
                  name: 'Flan',
                  category: 'Dessert',
                  area: 'Uruguayan',
                  instructions: '',
                  ingredients: [],
                ),
              ),
            ),
          );
        },
      ),
    );

    await tester.tap(find.text('Add to plan'));
    await tester.pumpAndSettle();

    expect(find.text('form'), findsOneWidget);
    final args = received as PlanFormArgs;
    expect(args.recipeId, '52855');
    expect(args.recipeName, 'Flan');
  });
}
