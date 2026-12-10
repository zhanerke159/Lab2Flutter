import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_meal_db/core/api/api_exception.dart';
import 'package:the_meal_db/core/widgets/error_view.dart';

Future<void> _pump(WidgetTester tester, ApiException error) {
  return tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: ErrorView(error: error, onRetry: () {}),
      ),
    ),
  );
}

void main() {
  testWidgets('503 shows the status and Retry works', (tester) async {
    var retries = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ErrorView(
            error: const ServerException(503),
            onRetry: () => retries++,
          ),
        ),
      ),
    );

    expect(find.textContaining('503'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Retry'));
    expect(retries, 1);
  });

  testWidgets('404 tells the user the item is gone', (tester) async {
    await _pump(tester, const NotFoundException());
    expect(find.textContaining('gone'), findsOneWidget);
  });

  testWidgets('no connection and bad response have their own texts', (
    tester,
  ) async {
    await _pump(tester, const NoConnectionException());
    expect(find.textContaining('No connection'), findsOneWidget);

    await _pump(tester, const BadResponseException('Meal.name: null'));
    await tester.pump();
    expect(find.textContaining('Unexpected answer'), findsOneWidget);
    // Детали поля в UI не попадают, они только в логе.
    expect(find.textContaining('Meal.name'), findsNothing);
  });
}
