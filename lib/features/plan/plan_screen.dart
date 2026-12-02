import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../auth/sign_out_button.dart';
import '../../core/app_routes.dart';
import 'data/plan_entry.dart';
import 'plan_body.dart';
import 'plan_done_badge.dart';
import 'plan_notifier.dart';

class PlanScreen extends StatelessWidget {
  const PlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // watch только в build: экран перерисуется при смене состояния.
    final state = context.watch<PlanNotifier>().state;
    return Scaffold(
      appBar: AppBar(
        title: const Text('My plan'),
        actions: const [PlanDoneBadge(), SignOutButton()],
      ),
      body: PlanBody(state: state),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _add(context),
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
    );
  }

  Future<void> _add(BuildContext context) async {
    final saved = await Navigator.pushNamed<PlanEntry>(
      context,
      AppRoutes.planForm,
    );
    if (!context.mounted || saved == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Added: ${saved.recipeName}')),
    );
  }
}