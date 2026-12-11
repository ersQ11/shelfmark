abstract final class Env {
  static const host = String.fromEnvironment(
    'API_HOST',
    defaultValue: 'openlibrary.org',
  );
  static const shelfOrigin = String.fromEnvironment('SHELF_ORIGIN');
  static const useFakes = bool.fromEnvironment('USE_FAKES');
  static const name = String.fromEnvironment('ENV', defaultValue: 'local');
}
