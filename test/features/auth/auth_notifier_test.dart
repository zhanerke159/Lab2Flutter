import 'package:flutter_test/flutter_test.dart';
import 'package:the_meal_db/core/api/api_exception.dart';
import 'package:the_meal_db/core/storage/memory_token_storage.dart';
import 'package:the_meal_db/features/auth/auth_notifier.dart';
import 'package:the_meal_db/features/auth/fake_auth_repository.dart';

void main() {
  test('sign in stores the token', () async {
    final storage = MemoryTokenStorage();
    final auth = AuthNotifier(FakeAuthRepository(), storage);

    await auth.signIn('emilys', 'emilyspass');

    expect(await storage.readToken(), isNotNull);
    expect(auth.busy, isFalse);
  });

  test('a wrong password stores nothing and keeps the error', () async {
    final storage = MemoryTokenStorage();
    final auth = AuthNotifier(FakeAuthRepository(), storage);

    await expectLater(
      auth.signIn('emilys', '1'),
      throwsA(isA<ClientException>()),
    );

    expect(await storage.readToken(), isNull);
    expect(auth.busy, isFalse);
  });

  test('sign out deletes the token', () async {
    final storage = MemoryTokenStorage();
    final auth = AuthNotifier(FakeAuthRepository(), storage);
    await auth.signIn('emilys', 'emilyspass');

    await auth.signOut();

    expect(await storage.readToken(), isNull);
  });

  test('a second tap while busy sends one request', () async {
    var calls = 0;
    final repo = _CountingRepository(() => calls++);
    final auth = AuthNotifier(repo, MemoryTokenStorage());

    final first = auth.signIn('a', 'abcd');
    await auth.signIn('a', 'abcd');
    await first;

    expect(calls, 1);
  });
}

class _CountingRepository extends FakeAuthRepository {
  _CountingRepository(this._onCall);

  final void Function() _onCall;

  @override
  Future<String> signIn(String username, String password) async {
    _onCall();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    return 't';
  }
}
