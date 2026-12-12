import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_error_text.dart';
import '../catalogue/meal_repository.dart';
import '../plan/data/plan_entry.dart';
import '../plan/plan_notifier.dart';
import '../plan/plan_state.dart';
import 'shopping_list.dart';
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
}

List<PlanEntry> _plannedEntries(BuildContext context) {
  final state = context.read<PlanNotifier>().state;
  return state is PlanLoaded ? state.entries : const [];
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
                child: Text('${notifier.checkedCount}/${notifier.totalCount}'),
              ),
            ),
        ],
      ),
      body: switch (state) {
        ShoppingLoading() => const Center(child: CircularProgressIndicator()),
        ShoppingFailed(:final error) => _Failed(
          message: apiErrorText(error),
          onRetry: () => notifier.load(_plannedEntries(context)),
        ),
        ShoppingLoaded() when state.isEmpty => const _Empty(),
        ShoppingLoaded() => _Loaded(state: state),
      },
    );
  }
}

class _Loaded extends StatelessWidget {
  const _Loaded({required this.state});

  final ShoppingLoaded state;

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<ShoppingNotifier>();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: SegmentedButton<ShoppingMode>(
            segments: const [
              ButtonSegment(value: ShoppingMode.all, label: Text('All')),
              ButtonSegment(value: ShoppingMode.byMeal, label: Text('By meal')),
            ],
            selected: {notifier.mode},
            onSelectionChanged: (selection) =>
                notifier.setMode(selection.first),
          ),
        ),
        Expanded(
          child: switch (notifier.mode) {
            ShoppingMode.all => ListView(
              children: [
                for (final item in state.items)
                  _ItemTile(item: item, checkKey: item.key),
              ],
            ),
            ShoppingMode.byMeal => ListView(
              children: [
                for (final group in state.groups) ...[
                  _GroupHeader(title: group.mealName),
                  for (final item in group.items)
                    _ItemTile(item: item, checkKey: group.keyFor(item)),
                ],
              ],
            ),
          },
        ),
      ],
    );
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(title, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}

class _ItemTile extends StatelessWidget {
  const _ItemTile({required this.item, required this.checkKey});

  final ShoppingItem item;
  final String checkKey;

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<ShoppingNotifier>();
    final checked = notifier.isChecked(checkKey);
    return CheckboxListTile(
      value: checked,
      onChanged: (_) => notifier.toggle(checkKey),
      title: Text(
        item.name,
        style: checked
            ? const TextStyle(decoration: TextDecoration.lineThrough)
            : null,
      ),
      subtitle: item.amount.isEmpty ? null : Text(item.amount),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Text(
          'Nothing to buy. Add meals to your plan and they will appear here.',
          textAlign: TextAlign.center,
        ),
      ),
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
