import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/config/app_config.dart';

void main() {
  group('AppConfig.development', () {
    test('uses the configured development API address', () {
      expect(AppConfig.development.environment, AppEnvironment.development);
      expect(
        AppConfig.development.apiBaseUrl,
        anyOf(
          'http://10.0.2.2:8000/api/',
          startsWith('http://'),
        ),
      );
      expect(AppConfig.development.isProduction, isFalse);
    });
  });

  group('AppConfig.production', () {
    test('accepts a valid HTTPS API URL', () {
      final config = AppConfig.production(
        apiBaseUrl: 'https://api.example.com/api/',
      );

      expect(config.environment, AppEnvironment.production);
      expect(config.apiBaseUrl, 'https://api.example.com/api/');
      expect(config.isProduction, isTrue);
    });

    test('rejects an empty API URL', () {
      expect(() => AppConfig.production(apiBaseUrl: ''), throwsArgumentError);
    });

    test('rejects an HTTP API URL', () {
      expect(
        () => AppConfig.production(apiBaseUrl: 'http://api.example.com/api/'),
        throwsArgumentError,
      );
    });

    test('rejects an invalid API URL', () {
      expect(
        () => AppConfig.production(apiBaseUrl: 'not-a-url'),
        throwsArgumentError,
      );
    });
  });
}
