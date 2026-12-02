import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'plan_notifier.dart';

class PlanDoneBadge extends StatelessWidget {
  const PlanDoneBadge({super.key});

  @override
  Widget build(BuildContext context) {
    // select: значок перерисовывается только когда меняется число
    // выполненных, а не при каждом изменении списка.
    final done = context.select<PlanNotifier, int>((n) => n.doneCount);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Chip(
        avatar: const Icon(Icons.check, size: 16),
        label: Text('$done done'),
      ),
    );
  }
} 