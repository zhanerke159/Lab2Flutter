import 'package:flutter_test/flutter_test.dart';
import 'package:the_meal_db/features/profile/photo_gateway.dart';
import 'package:the_meal_db/features/profile/photo_outcome.dart';
import 'package:the_meal_db/features/profile/photo_result.dart';
import 'package:the_meal_db/features/profile/photo_source.dart';
import 'package:the_meal_db/features/profile/profile_notifier.dart';
import 'package:the_meal_db/features/profile/profile_storage.dart';

class _ScriptedGateway implements PhotoGateway {
  _ScriptedGateway(this.results, {this.delay = Duration.zero});

  final List<PhotoResult> results;
  final Duration delay;
  final discarded = <String>[];
  int calls = 0;

  @override
  Future<PhotoResult> pick(PhotoSource source) async {
    calls++;
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    return results.removeAt(0);
  }

  @override
  Future<void> discard(String path) async => discarded.add(path);

  @override
  Future<bool> openSettings() async => true;
}

class _MemoryStorage implements ProfileStorage {
  String? path;

  @override
  Future<String?> readPhotoPath() async => path;

  @override
  Future<void> writePhotoPath(String value) async => path = value;

  String? username;

  @override
  Future<String?> readUsername() async => username;

  @override
  Future<void> writeUsername(String value) async => username = value;

  @override
  Future<void> clearUsername() async => username = null;
}

void main() {
  test('a picked photo is shown and saved', () async {
    final storage = _MemoryStorage();
    final notifier = ProfileNotifier(
      _ScriptedGateway([const PhotoResult(PhotoOutcome.picked, '/a.jpg')]),
      storage,
    );

    final outcome = await notifier.change(PhotoSource.camera);

    expect(outcome, PhotoOutcome.picked);
    expect(notifier.photoPath, '/a.jpg');
    expect(storage.path, '/a.jpg');
  });

  test('cancel keeps the old photo', () async {
    final notifier = ProfileNotifier(
      _ScriptedGateway([const PhotoResult(PhotoOutcome.cancelled)]),
      _MemoryStorage(),
      photoPath: '/old.jpg',
    );

    final outcome = await notifier.change(PhotoSource.gallery);

    expect(outcome, PhotoOutcome.cancelled);
    expect(notifier.photoPath, '/old.jpg');
  });

  test('permanently denied is reported and nothing is saved', () async {
    final storage = _MemoryStorage();
    final notifier = ProfileNotifier(
      _ScriptedGateway([const PhotoResult(PhotoOutcome.permanentlyDenied)]),
      storage,
    );

    final outcome = await notifier.change(PhotoSource.camera);

    expect(outcome, PhotoOutcome.permanentlyDenied);
    expect(notifier.photoPath, isNull);
    expect(storage.path, isNull);
  });

  test('a new photo discards the old file', () async {
    final gateway = _ScriptedGateway([
      const PhotoResult(PhotoOutcome.picked, '/new.jpg'),
    ]);
    final notifier = ProfileNotifier(
      gateway,
      _MemoryStorage(),
      photoPath: '/old.jpg',
    );

    await notifier.change(PhotoSource.camera);

    expect(gateway.discarded, ['/old.jpg']);
  });

  test('a second call while busy does nothing', () async {
    final gateway = _ScriptedGateway([
      const PhotoResult(PhotoOutcome.picked, '/a.jpg'),
    ], delay: const Duration(milliseconds: 20));
    final notifier = ProfileNotifier(gateway, _MemoryStorage());

    final first = notifier.change(PhotoSource.camera);
    final second = await notifier.change(PhotoSource.camera);
    await first;

    expect(second, PhotoOutcome.cancelled);
    expect(gateway.calls, 1);
  });

  test('username is saved and cleared', () async {
    final storage = _MemoryStorage();
    final notifier = ProfileNotifier(_ScriptedGateway([]), storage);

    await notifier.setUsername('emilys');
    expect(notifier.username, 'emilys');
    expect(storage.username, 'emilys');

    await notifier.clearUsername();
    expect(notifier.username, isNull);
    expect(storage.username, isNull);
  });
}
