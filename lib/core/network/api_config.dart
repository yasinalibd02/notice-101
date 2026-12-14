/// Settings for the (mock) notices API. No real server or keys are used.
abstract final class ApiConfig {
  /// Fictional host. Requests never leave the device: a mock adapter answers them.
  static const String baseUrl = 'https://api.notice101.mock';

  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 15);
}
