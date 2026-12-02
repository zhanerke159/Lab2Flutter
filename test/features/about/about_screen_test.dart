import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:the_meal_db/core/env.dart';
import 'package:the_meal_db/features/about/about_screen.dart';

Future<PackageInfo> _info() async => PackageInfo(
  appName: 'Meal Planner',
  packageName: 'kz.test.meal',
  version: '1.0.1',
  buildNumber: '2',
);

void main() {
  testWidgets('shows version, mode, environment and host', (tester) async {
    await tester.pumpWidget(MaterialApp(home: AboutScreen(loadInfo: _info)));
    await tester.pumpAndSettle();

    expect(find.text('1.0.1 (2)'), findsOneWidget);
    expect(find.text('debug'), findsOneWidget);
    expect(find.text(Env.name), findsOneWidget);
    expect(find.text(Env.host), findsOneWidget);
  });

  testWidgets('a failed lookup shows "unknown", not a crash', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AboutScreen(loadInfo: () => Future.error(StateError('no info'))),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('unknown'), findsOneWidget);
  });
}
