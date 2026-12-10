import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/app_routes.dart';
import '../../core/widgets/empty_view.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/loading_view.dart';
import 'plan_list.dart';
import 'plan_notifier.dart';
import 'plan_state.dart';

/// Четыре состояния: загрузка, ошибка, пусто, данные.
class PlanBody extends StatelessWidget {
  const PlanBody({super.key, required this.state});

  final PlanState state;

  @override
  Widget build(BuildContext context) {
    final notifier = context.read<PlanNotifier>();
    return switch (state) {
      PlanLoading() => const LoadingView(),
      PlanFailed(:final error) => ErrorView(
        error: error,
        onRetry: notifier.retry,
      ),
      PlanLoaded(isEmpty: true) => EmptyView(
        message: 'Your plan is empty. Add the first meal.',
        actionLabel: 'Add meal',
        onAction: () => Navigator.pushNamed(context, AppRoutes.planForm),
      ),
      final PlanLoaded loaded => PlanList(entries: loaded.entries),
    };
  }
}
