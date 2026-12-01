import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/empty_view.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/loading_view.dart';
import 'catalogue_notifier.dart';
import 'catalogue_state.dart';
import 'meals_list.dart';

/// Четыре состояния: загрузка, ошибка, пусто, данные.
class CatalogueBody extends StatelessWidget {
  const CatalogueBody({super.key, required this.state});

  final CatalogueState state;

  @override
  Widget build(BuildContext context) {
    final notifier = context.read<CatalogueNotifier>();
    return switch (state) {
      CatalogueLoading() => const LoadingView(),
      CatalogueFailed(:final error) => ErrorView(
        error: error,
        onRetry: notifier.retry,
      ),
      CatalogueLoaded(isEmpty: true) => EmptyView(
        message: 'No meals found. Try another search.',
        actionLabel: 'Show all',
        onAction: () => notifier.search(''),
      ),
      final CatalogueLoaded loaded => MealsList(data: loaded),
    };
  }
}
