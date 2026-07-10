class MobilityEnvConfig {
  MobilityEnvConfig._();

  static const String osrmBaseUrl = String.fromEnvironment(
    'OSRM_BASE_URL',
    defaultValue: 'https://router.project-osrm.org',
  );

  static const double baseFareInr = 40.0;
  static const double perKmRateInr = 14.0;
  static const double perMinuteRateInr = 2.0;
  static const double minFareInr = 55.0;
}
