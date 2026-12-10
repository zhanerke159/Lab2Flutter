import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:the_meal_db/features/profile/edit_name_dialog.dart';

class _Harness extends StatefulWidget {
  const _Harness();

  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> {
  String? result;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          FilledButton(
            onPressed: () async {
              final name = await showDialog<String>(
                context: context,
                builder: (_) => const EditNameDialog(initial: 'emilys'),
              );
              setState(() => result = name);
            },
            child: const Text('open'),
          ),
          Text('result: $result'),
        ],
      ),
    );
  }
}

Future<void> _open(WidgetTester tester) async {
  await tester.pumpWidget(const MaterialApp(home: _Harness()));
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  test('validateDisplayName checks empty and too long', () {
    expect(validateDisplayName('  '), 'Enter a name');
    expect(validateDisplayName('a' * 21), 'At most 20 characters');
    expect(validateDisplayName('Aigerim'), isNull);
  });

  testWidgets('empty name shows the error and keeps the dialog open', (
    tester,
  ) async {
    await _open(tester);

    await tester.enterText(find.byType(TextFormField), '');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pump();

    expect(find.text('Enter a name'), findsOneWidget);
    expect(find.text('Edit name'), findsOneWidget);
  });

  testWidgets('a valid name is trimmed and returned', (tester) async {
    await _open(tester);

    await tester.enterText(find.byType(TextFormField), '  Aigerim ');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(find.text('result: Aigerim'), findsOneWidget);
  });
}
