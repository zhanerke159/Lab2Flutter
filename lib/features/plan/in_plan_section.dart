import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'meal_plan_summary.dart';
import 'plan_notifier.dart';

class InPlanSection extends StatelessWidget {
  const InPlanSection({super.key, required this.mealId});

  final String mealId;

  @override
  Widget build(BuildContext context) {
    final summary = context.select<PlanNotifier, MealPlanSummary>(
      (n) => n.summaryFor(mealId),
    );
    return InPlanBanner(summary: summary);
  }
}

class InPlanBanner extends StatelessWidget {
  const InPlanBanner({super.key, required this.summary});

  final MealPlanSummary summary;

  @override
  Widget build(BuildContext context) {
    final next = summary.nextLabel;
    return Card(
      child: ListTile(
        leading: Icon(
          summary.isEmpty ? Icons.event_busy_outlined : Icons.event_available,
        ),
        title: Text(
          summary.isEmpty
              ? 'Not in your plan yet'
              : 'In your plan: ${summary.total}× (${summary.done} done)',
        ),
        subtitle: next == null ? null : Text('Next: $next'),
      ),
    );
  }
}
