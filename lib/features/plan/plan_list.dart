import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'data/plan_entry.dart';
import 'plan_notifier.dart';
import 'plan_tile.dart';

/// Список записей. Тянется вниз: обновляется с сервера.
class PlanList extends StatelessWidget {
  const PlanList({super.key, required this.entries});

  final List<PlanEntry> entries;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () => context.read<PlanNotifier>().refresh(),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 88),
        itemCount: entries.length,
        itemBuilder: (_, i) => PlanTile(entry: entries[i]),
      ),
    );
  }
}
