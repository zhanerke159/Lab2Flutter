import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_error_text.dart';
import '../../core/api/api_exception.dart';
import '../../core/app_routes.dart';
import '../catalogue/meal_image.dart';
import 'data/plan_entry.dart';
import 'data/plan_status.dart';
import 'plan_form_args.dart';
import 'plan_notifier.dart';

class PlanTile extends StatelessWidget {
  const PlanTile({super.key, required this.entry});

  final PlanEntry entry;

  @override
  Widget build(BuildContext context) {
    final busy = context.select<PlanNotifier, bool>((n) => n.busy);
    final status = _statusLabel(entry.status);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: MealImage(url: entry.thumbUrl, width: 56, height: 56),
        title: Text(
          entry.recipeName,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text('${entry.mealType} · ${entry.dayLabel} · $status'),
        onTap: () => _edit(context),
        trailing: IconButton(
          tooltip: 'Delete',
          icon: const Icon(Icons.delete_outline),
          onPressed: busy ? null : () => _confirmDelete(context),
        ),
      ),
    );
  }

  String _statusLabel(PlanStatus status) => switch (status) {
    PlanStatus.done => 'Done',
    PlanStatus.today => 'Today',
    PlanStatus.overdue => 'Overdue',
    PlanStatus.upcoming => 'Upcoming',
  };

  Future<void> _edit(BuildContext context) async {
    final saved = await Navigator.pushNamed<PlanEntry>(
      context,
      AppRoutes.planForm,
      arguments: PlanFormArgs(entry: entry),
    );
    if (!context.mounted || saved == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Saved: ${saved.recipeName}')),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final notifier = context.read<PlanNotifier>();
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete from plan?'),
        content: Text(entry.recipeName),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await notifier.remove(entry.id);
    } on ApiException catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(apiErrorText(error))));
    }
  }
}