import 'package:material_ui/material_ui.dart';

import '../../core/app_routes.dart';
import '../plan/data/plan_entry.dart';
import '../plan/plan_form_args.dart';
import 'meal.dart';

/// Открывает форму плана с уже заполненным блюдом из каталога.
/// Так в записи попадает настоящий recipeId, и по нему работает список покупок.
class AddToPlanButton extends StatelessWidget {
  const AddToPlanButton({super.key, required this.meal});

  final Meal meal;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: () => _add(context),
      icon: const Icon(Icons.event_available),
      label: const Text('Add to plan'),
    );
  }

  Future<void> _add(BuildContext context) async {
    final saved = await Navigator.pushNamed<PlanEntry>(
      context,
      AppRoutes.planForm,
      arguments: PlanFormArgs(
        recipeId: meal.id,
        recipeName: meal.name,
        thumbUrl: meal.thumbnail,
      ),
    );
    if (!context.mounted || saved == null) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Added: ${saved.recipeName}')));
  }
}
