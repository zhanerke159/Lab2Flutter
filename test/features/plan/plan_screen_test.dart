import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:the_meal_db/core/api/api_exception.dart';
import 'package:the_meal_db/features/plan/data/fake_plan_repository.dart';
import 'package:the_meal_db/features/plan/plan_notifier.dart';
import 'package:the_meal_db/features/plan/plan_screen.dart';

Widget _app(PlanNotifier notifier) => ChangeNotifierProvider.value(
  value: notifier,
  child: const MaterialApp(home: PlanScreen()),
);

void main() {
  testWidgets('error state shows the message and Retry reloads', (
      tester,
      ) async {
    final repo = FakePlanRepository(failure: const NoConnectionException());
    final notifier = PlanNotifier(repo);
    await tester.pumpWidget(_app(notifier));
    await notifier.load();
    await tester.pump();

    expect(find.textContaining('No connection'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    repo.failure = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Teriyaki Chicken Casserole'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
  });

  testWidgets('empty state offers an action', (tester) async {
    final notifier = PlanNotifier(FakePlanRepository(initial: const []));
    await tester.pumpWidget(_app(notifier));
    await notifier.load();
    await tester.pump();

    expect(find.textContaining('plan is empty'), findsOneWidget);
    expect(find.text('Add meal'), findsOneWidget);
  });

  testWidgets('data state shows entries and the done badge', (tester) async {
    final notifier = PlanNotifier(FakePlanRepository());
    await tester.pumpWidget(_app(notifier));
    await notifier.load();
    await tester.pump();

    expect(find.text('Spicy Arrabiata Penne'), findsOneWidget);
    expect(find.text('1 done'), findsOneWidget);
  });
}