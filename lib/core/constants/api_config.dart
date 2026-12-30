class ApiConfig {
  const ApiConfig._();

  static const String baseUrl = 'https://reqres.in/api';
  static const String usersPath = '/users';
  static const int defaultPerPage = 10;
  static const Duration requestTimeout = Duration(seconds: 15);

  /// Provided at run/build time via:
  /// flutter run --dart-define=REQRES_API_KEY=your_api_key
  static const String apiKey = String.fromEnvironment('REQRES_API_KEY');

  static bool get hasApiKey => apiKey.trim().isNotEmpty;
}
