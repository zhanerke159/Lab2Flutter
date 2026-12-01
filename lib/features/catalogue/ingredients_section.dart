import 'package:material_ui/material_ui.dart';

import 'ingredient.dart';

/// Вложенные объекты блюда: ингредиент и его количество.
class IngredientsSection extends StatelessWidget {
  const IngredientsSection({super.key, required this.ingredients});

  final List<Ingredient> ingredients;

  @override
  Widget build(BuildContext context) {
    if (ingredients.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Ingredients', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        for (final ingredient in ingredients) _row(ingredient),
      ],
    );
  }

  Widget _row(Ingredient ingredient) {
    final measure = ingredient.measure;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(child: Text(ingredient.name)),
          if (measure != null) Text(measure),
        ],
      ),
    );
  }
}
