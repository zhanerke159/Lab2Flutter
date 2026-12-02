import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:the_meal_db/core/storage/memory_token_storage.dart';
import 'package:the_meal_db/features/auth/auth_notifier.dart';
import 'package:the_meal_db/features/auth/fake_auth_repository.dart';
import 'package:the_meal_db/features/auth/login_screen.dart';

Widget _app() => ChangeNotifierProvider(
  create: (_) => AuthNotifier(FakeAuthRepository(), MemoryTokenStorage()),
  child: const MaterialApp(home: LoginScreen()),
);

void main() {
  testWidgets('empty fields show validation errors', (tester) async {
    await tester.pumpWidget(_app());

    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pump();

    expect(find.text('Enter your username'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);
  });

  testWidgets('a wrong password shows the server error', (tester) async {
    await tester.pumpWidget(_app());

    await tester.enterText(find.byType(TextFormField).first, 'emilys');
    await tester.enterText(find.byType(TextFormField).last, '1');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Wrong username or password.'), findsOneWidget);
  });
}
