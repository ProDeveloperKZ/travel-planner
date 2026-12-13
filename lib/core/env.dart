abstract final class Env {
  static const String catalogueHost = String.fromEnvironment(
    'CATALOGUE_HOST',
    defaultValue: 'countries.dev',
  );
  static const String tripsHost = String.fromEnvironment(
    'TRIPS_HOST',
    defaultValue: '10.0.2.2:3000',
  );
  static const bool useFakes = bool.fromEnvironment('USE_FAKES');
  static const String name = String.fromEnvironment(
    'ENV',
    defaultValue: 'local',
  );
}
