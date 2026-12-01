/// Konfigurasi akses REST API.
///
/// Token gratis didaftarkan di https://aqicn.org/data-platform/token/
class ApiConfig {
  const ApiConfig._();

  static const String waqiToken = String.fromEnvironment(
    'WAQI_TOKEN',
    defaultValue: 'c3a2bae6560883fe7ad3b150b7fc144da2ac8ec1',
  );
}