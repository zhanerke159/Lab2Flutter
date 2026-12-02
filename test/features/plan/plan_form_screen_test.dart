import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:the_meal_db/features/plan/data/fake_plan_repository.dart';
import 'package:the_meal_db/features/plan/data/plan_entry.dart';
import 'package:the_meal_db/features/plan/plan_form_screen.dart';
import 'package:the_meal_db/features/plan/plan_notifier.dart';

/// Главный экран с кнопкой, которая открывает форму и запоминает результат.
Future<void> _openForm(
    WidgetTester tester,
    PlanNotifier notifier,
    void Function(PlanEntry?) onResult,
    ) async {
  await tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: notifier,
      child: MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              final result = await Navigator.of(context).push<PlanEntry>(
                MaterialPageRoute(builder: (_) => const PlanFormScreen()),
              );
              onResult(result);
            },
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('empty name shows an error and nothing is saved', (
      tester,
      ) async {
    final repo = FakePlanRepository();
    await _openForm(tester, PlanNotifier(repo), (_) {});

    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pump();

    expect(find.text('Enter the meal name'), findsOneWidget);
    expect((await repo.getAll()).length, 3);
  });

  testWidgets('a valid form saves and returns the entry', (tester) async {
    final repo = FakePlanRepository();
    PlanEntry? result;
    await _openForm(tester, PlanNotifier(repo), (value) => result = value);

    await tester.enterText(find.byType(TextFormField).first, 'Pancakes');
    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(result?.recipeName, 'Pancakes');
    expect((await repo.getAll()).length, 4);
  });

  testWidgets('a dirty form asks before leaving, a clean one does not', (
      tester,
      ) async {
    final notifier = PlanNotifier(FakePlanRepository());
    await _openForm(tester, notifier, (_) {});

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsNothing);
    expect(find.text('open'), findsOneWidget);

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'x');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);
  });
}