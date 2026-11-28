/// Единственное место, где читаются --dart-define.
abstract final class Env {
  /// Имя окружения: dev / prod.
  static const name = String.fromEnvironment('ENV', defaultValue: 'dev');

  /// Хост каталога (TheMealDB).
  static const host = String.fromEnvironment(
    'HOST',
    defaultValue: 'www.themealdb.com',
  );

  /// Запуск без сети: все репозитории Fake...
  static const useFakes = bool.fromEnvironment('USE_FAKES');
}
