import 'package:material_ui/material_ui.dart';

import '../plan/in_plan_section.dart';
import 'add_to_plan_button.dart';
import 'ingredients_section.dart';
import 'link_button.dart';
import 'meal.dart';
import 'meal_image.dart';

/// Всё про одно блюдо. Кнопку назад Flutter рисует сам: без BackButton и leading.
class MealDetailScreen extends StatelessWidget {
  const MealDetailScreen({super.key, required this.meal});

  final Meal meal;

  @override
  Widget build(BuildContext context) {
    final instructions = meal.instructions;
    final youtube = meal.youtubeUrl;
    final source = meal.sourceUrl;
    return Scaffold(
      appBar: AppBar(title: Text(meal.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          MealImage(
            url: meal.thumbnail,
            width: double.infinity,
            height: 220,
            variant: 'medium',
          ),
          const SizedBox(height: 12),
          Wrap(spacing: 8, children: _chips()),
          const SizedBox(height: 12),
          InPlanSection(mealId: meal.id),
          const SizedBox(height: 12),
          AddToPlanButton(meal: meal),
          const SizedBox(height: 16),
          IngredientsSection(ingredients: meal.ingredients),
          if (instructions != null) ...[
            const SizedBox(height: 16),
            Text(
              'Instructions',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(instructions),
          ],
          const SizedBox(height: 16),
          if (youtube != null)
            LinkButton(
              label: 'Watch on YouTube',
              url: youtube,
              icon: Icons.play_circle_outline,
            ),
          if (source != null) LinkButton(label: 'Open source', url: source),
        ],
      ),
    );
  }

  List<Widget> _chips() => [
    for (final text in [meal.category, meal.area, ...meal.tagList].nonNulls)
      Chip(label: Text(text)),
  ];
}
