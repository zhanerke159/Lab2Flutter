import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:the_meal_db/core/app_routes.dart';
import 'package:the_meal_db/core/session/session_guard.dart';
import 'package:the_meal_db/core/storage/memory_token_storage.dart';

Future<SessionGuard> _pumpApp(WidgetTester tester, {String? token}) async {
  final storage = MemoryTokenStorage();
  if (token != null) await storage.writeToken(token);
  final guard = SessionGuard(storage);
  await tester.pumpWidget(
    MaterialApp(
      navigatorKey: guard.navigatorKey,
      initialRoute: AppRoutes.catalogue,
      routes: {
        AppRoutes.catalogue: (_) => const Text('home'),
        AppRoutes.login: (_) => const Text('login'),
      },
    ),
  );
  return guard;
}

void main() {
  testWidgets('expired session clears the token and opens login', (
    tester,
  ) async {
    final guard = await _pumpApp(tester, token: 'abc');
    expect(find.text('home'), findsOneWidget);

    await guard.expire();
    await tester.pumpAndSettle();

    expect(find.text('login'), findsOneWidget);
    expect(find.text('home'), findsNothing);
  });

  testWidgets('without a token nothing happens', (tester) async {
    final guard = await _pumpApp(tester);

    await guard.expire();
    await tester.pumpAndSettle();

    expect(find.text('home'), findsOneWidget);
    expect(find.text('login'), findsNothing);
  });
}
