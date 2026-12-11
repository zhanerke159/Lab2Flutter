import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:the_meal_db/features/catalogue/catalogue_search_field.dart';

Widget _app(List<String> sent) => MaterialApp(
  home: Scaffold(
    body: CatalogueSearchField(initialText: '', onSubmitted: sent.add),
  ),
);

void main() {
  testWidgets('typing sends one query after the pause', (tester) async {
    final sent = <String>[];
    await tester.pumpWidget(_app(sent));

    await tester.enterText(find.byType(TextField), 'chi');
    await tester.enterText(find.byType(TextField), 'chicken');
    expect(sent, isEmpty); // ещё не прошла пауза

    await tester.pump(const Duration(milliseconds: 500));
    expect(sent, ['chicken']); // один запрос, только последний текст
  });

  testWidgets('Enter sends the query at once', (tester) async {
    final sent = <String>[];
    await tester.pumpWidget(_app(sent));

    await tester.enterText(find.byType(TextField), 'soup');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();
    expect(sent, ['soup']);

    await tester.pump(const Duration(milliseconds: 500));
    expect(sent, ['soup']); // таймер отменён, второго запроса нет
  });

  testWidgets('the clear button empties the field and sends ""', (
    tester,
  ) async {
    final sent = <String>[];
    await tester.pumpWidget(_app(sent));

    await tester.enterText(find.byType(TextField), 'soup');
    await tester.tap(find.byIcon(Icons.close));
    await tester.pump();

    expect(sent.last, '');
    expect(find.text('soup'), findsNothing);
  });
}
