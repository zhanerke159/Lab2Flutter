import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'catalogue_notifier.dart';
import 'catalogue_state.dart';
import 'meal_card.dart';
import 'stale_banner.dart';

/// Список блюд; от 600 px шириной — сетка. Тянется вниз — обновляется.
class MealsList extends StatelessWidget {
  const MealsList({super.key, required this.data});

  final CatalogueLoaded data;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (data.isStale) const StaleBanner(),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => context.read<CatalogueNotifier>().refresh(),
            child: LayoutBuilder(builder: _buildItems),
          ),
        ),
      ],
    );
  }

  Widget _buildItems(BuildContext context, BoxConstraints constraints) {
    const scroll = AlwaysScrollableScrollPhysics();
    final meals = data.meals;
    if (constraints.maxWidth >= 600) {
      return GridView.builder(
        physics: scroll,
        padding: const EdgeInsets.all(8),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 3.2,
        ),
        itemCount: meals.length,
        itemBuilder: (_, i) => MealCard(meal: meals[i]),
      );
    }
    return ListView.builder(
      physics: scroll,
      padding: const EdgeInsets.all(8),
      itemCount: meals.length,
      itemBuilder: (_, i) =>
          SizedBox(height: 96, child: MealCard(meal: meals[i])),
    );
  }
}
