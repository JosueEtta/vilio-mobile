enum AppEnvironment { development, production }

class AppConfig {
  const AppConfig({required this.environment, required this.apiBaseUrl});

  final AppEnvironment environment;
  final String apiBaseUrl;

  bool get isProduction => environment == AppEnvironment.production;

  static const _developmentApiBaseUrl = String.fromEnvironment(
    'DEV_API_BASE_URL',
    defaultValue: 'http://192.168.1.152:8000/api/',
  );

  static const development = AppConfig(
    environment: AppEnvironment.development,
    apiBaseUrl: _developmentApiBaseUrl,
  );

  static const _productionApiBaseUrl = String.fromEnvironment('API_BASE_URL');

  static AppConfig production({String? apiBaseUrl}) {
    final resolvedApiBaseUrl = apiBaseUrl ?? _productionApiBaseUrl;

    if (resolvedApiBaseUrl.trim().isEmpty) {
      throw ArgumentError(
        'Production API_BASE_URL is required. '
        'Pass --dart-define=API_BASE_URL=https://your-api-domain/api/.',
      );
    }

    final uri = Uri.tryParse(resolvedApiBaseUrl);
    if (uri == null || !uri.hasAuthority || uri.host.isEmpty) {
      throw ArgumentError.value(
        resolvedApiBaseUrl,
        'apiBaseUrl',
        'A valid absolute API URL is required.',
      );
    }

    if (uri.scheme != 'https') {
      throw ArgumentError.value(
        resolvedApiBaseUrl,
        'apiBaseUrl',
        'Production API URLs must use HTTPS.',
      );
    }

    return AppConfig(
      environment: AppEnvironment.production,
      apiBaseUrl: resolvedApiBaseUrl,
    );
  }
}
