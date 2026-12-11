import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_error_text.dart';
import '../catalogue/meal_repository.dart';
import '../plan/data/plan_entry.dart';
import '../plan/plan_notifier.dart';
import '../plan/plan_state.dart';
import 'shopping_notifier.dart';
import 'shopping_state.dart';

class ShoppingScreen extends StatelessWidget {
  const ShoppingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) {
        final notifier = ShoppingNotifier(context.read<MealRepository>());
        notifier.load(_plannedEntries(context));
        return notifier;
      },
      child: const _ShoppingView(),
    );
  }

  static List<PlanEntry> _plannedEntries(BuildContext context) {
    final state = context.read<PlanNotifier>().state;
    return state is PlanLoaded ? state.entries : const [];
  }
}

class _ShoppingView extends StatelessWidget {
  const _ShoppingView();

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<ShoppingNotifier>();
    final state = notifier.state;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping list'),
        actions: [
          if (state is ShoppingLoaded && !state.isEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Text('${notifier.checkedCount}/${state.items.length}'),
              ),
            ),
        ],
      ),
      body: switch (state) {
        ShoppingLoading() => const Center(child: CircularProgressIndicator()),
        ShoppingFailed(:final error) => _Failed(
          message: apiErrorText(error),
          onRetry: () => _reload(context),
        ),
        ShoppingLoaded(:final items) when items.isEmpty => const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Nothing to buy. Add meals to your plan '
              'and they will appear here.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
        ShoppingLoaded(:final items) => ListView.builder(
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            final checked = notifier.isChecked(item.key);
            return CheckboxListTile(
              value: checked,
              onChanged: (_) => notifier.toggle(item.key),
              title: Text(
                item.name,
                style: checked
                    ? const TextStyle(decoration: TextDecoration.lineThrough)
                    : null,
              ),
              subtitle: item.amount.isEmpty ? null : Text(item.amount),
            );
          },
        ),
      },
    );
  }

  void _reload(BuildContext context) {
    final plan = context.read<PlanNotifier>().state;
    context.read<ShoppingNotifier>().load(
      plan is PlanLoaded ? plan.entries : const [],
    );
  }
}

class _Failed extends StatelessWidget {
  const _Failed({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}
