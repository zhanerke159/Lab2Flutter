import 'package:flutter_test/flutter_test.dart';
import 'package:the_meal_db/core/api/api_exception.dart';
import 'package:the_meal_db/features/catalogue/fake_meal_repository.dart';

void main() {
  test('is deterministic', () async {
    final a = await FakeMealRepository().search('chicken');
    final b = await FakeMealRepository().search('chicken');
    expect(a.meals.map((m) => m.id), b.meals.map((m) => m.id));
    expect(a.meals.length, 2);
  });

  test('search is case-insensitive', () async {
    final result = await FakeMealRepository().search('SALMON');
    expect(result.meals.single.name, 'Salmon Teriyaki');
  });

  test('can fail on demand', () {
    final repo = FakeMealRepository(failure: const NoConnectionException());
    expect(repo.search('a'), throwsA(isA<NoConnectionException>()));
  });

  test('unknown id -> NotFoundException', () {
    expect(
      FakeMealRepository().getById('999'),
      throwsA(isA<NotFoundException>()),
    );
  });
}
