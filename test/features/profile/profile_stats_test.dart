import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:the_meal_db/features/profile/profile_stats.dart';

void main() {
  testWidgets('shows planned and done counts', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: ProfileStatsView(planned: 5, done: 2)),
      ),
    );

    expect(find.text('5'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('Planned'), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);
  });
}
