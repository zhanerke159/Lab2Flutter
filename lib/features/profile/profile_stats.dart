import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../plan/plan_notifier.dart';
import '../plan/plan_state.dart';

class ProfileStats extends StatelessWidget {
  const ProfileStats({super.key});

  @override
  Widget build(BuildContext context) {
    final planned = context.select<PlanNotifier, int>(
      (n) => switch (n.state) {
        PlanLoaded(:final entries) => entries.length,
        _ => 0,
      },
    );
    final done = context.select<PlanNotifier, int>((n) => n.doneCount);
    return ProfileStatsView(planned: planned, done: done);
  }
}

class ProfileStatsView extends StatelessWidget {
  const ProfileStatsView({
    super.key,
    required this.planned,
    required this.done,
  });

  final int planned;
  final int done;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            icon: Icons.event_note,
            value: planned,
            label: 'Planned',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            icon: Icons.check_circle_outline,
            value: done,
            label: 'Done',
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card.filled(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          children: [
            Icon(icon, color: theme.colorScheme.primary),
            const SizedBox(height: 8),
            Text('$value', style: theme.textTheme.headlineMedium),
            Text(label, style: theme.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
