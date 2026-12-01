import 'package:material_ui/material_ui.dart';

import '../../core/app_routes.dart';
import 'meal.dart';
import 'meal_image.dart';

class MealCard extends StatelessWidget {
  const MealCard({super.key, required this.meal});

  final Meal meal;

  @override
  Widget build(BuildContext context) {
    final subtitle = [meal.category, meal.area].nonNulls.join(' · ');
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () =>
            Navigator.pushNamed(context, AppRoutes.detail, arguments: meal),
        child: Row(
          children: [
            MealImage(url: meal.thumbnail, width: 96, height: 96),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    meal.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  if (subtitle.isNotEmpty) Text(subtitle),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
