/// Единственное место, где читаются --dart-define.
abstract final class Env {
  /// Имя окружения: dev / prod.
  static const name = String.fromEnvironment('ENV', defaultValue: 'dev');

  /// Хост каталога (TheMealDB).
  static const host = String.fromEnvironment(
    'HOST',
    defaultValue: 'www.themealdb.com',
  );

  /// Хост коллекции (MockAPI.io).
  static const planHost = String.fromEnvironment(
    'PLAN_HOST',
    defaultValue: '6b0ad979ad1cde81211448a2.mockapi.io',
  );

  /// Хост входа (dummyjson.com).
  static const authHost = String.fromEnvironment(
    'AUTH_HOST',
    defaultValue: 'dummyjson.com',
  );

  /// Запуск без сети: все репозитории Fake...
  static const useFakes = bool.fromEnvironment('USE_FAKES');
}
