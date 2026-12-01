import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:the_meal_db/core/api/api_exception.dart';
import 'package:the_meal_db/features/catalogue/catalogue_notifier.dart';
import 'package:the_meal_db/features/catalogue/catalogue_screen.dart';
import 'package:the_meal_db/features/catalogue/fake_meal_repository.dart';

Widget _app(CatalogueNotifier notifier) => ChangeNotifierProvider.value(
  value: notifier,
  child: const MaterialApp(home: CatalogueScreen()),
);

void main() {
  testWidgets('error state shows the message and Retry reloads', (
    tester,
  ) async {
    final repo = FakeMealRepository(failure: const NoConnectionException());
    final notifier = CatalogueNotifier(repo);
    await tester.pumpWidget(_app(notifier));
    await notifier.load();
    await tester.pump();

    expect(find.textContaining('No connection'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    repo.failure = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Chicken Handi'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
  });

  testWidgets('empty state offers an action', (tester) async {
    final notifier = CatalogueNotifier(FakeMealRepository());
    await tester.pumpWidget(_app(notifier));
    await notifier.search('zzzzz');
    await tester.pump();

    expect(find.textContaining('No meals found'), findsOneWidget);
    await tester.tap(find.text('Show all'));
    await tester.pumpAndSettle();
    expect(find.text('Chicken Handi'), findsOneWidget);
  });
}
