import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'app_environment.dart';

class EnvConfig {
  final AppEnvironment environment;
  String apiBaseUrl;
  final String googleMapsApiKey;
  final String firebaseProjectId;
  final int connectTimeoutMs;
  final int receiveTimeoutMs;

  EnvConfig._({
    required this.environment,
    required this.apiBaseUrl,
    required this.googleMapsApiKey,
    required this.firebaseProjectId,
    required this.connectTimeoutMs,
    required this.receiveTimeoutMs,
  });

  static late EnvConfig _instance;

  static EnvConfig get instance => _instance;

  static void setApiBaseUrl(String newUrl) {
    _instance.apiBaseUrl = newUrl;
  }

  static const List<String> devFallbackUrls = [
    'http://172.16.10.255:3000/api/v1',
    'http://172.16.219.185:3000/api/v1',
    'http://127.0.0.1:3000/api/v1',
    'http://10.0.2.2:3000/api/v1',
    'http://localhost:3000/api/v1',
  ];

  static void initialize({required AppEnvironment environment}) {
    const String envApiBaseUrl = String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: '',
    );

    switch (environment) {
      case AppEnvironment.dev:
        final defaultDevUrl = (!kIsWeb && (Platform.isAndroid || Platform.isIOS))
            ? 'http://172.16.10.255:3000/api/v1'
            : 'http://localhost:3000/api/v1';

        _instance = EnvConfig._(
          environment: AppEnvironment.dev,
          apiBaseUrl: envApiBaseUrl.isNotEmpty ? envApiBaseUrl : defaultDevUrl,
          googleMapsApiKey: 'DEV_GOOGLE_MAPS_API_KEY_PLACEHOLDER',
          firebaseProjectId: 'sports-platform-dev',
          connectTimeoutMs: 15000,
          receiveTimeoutMs: 15000,
        );
        break;
      case AppEnvironment.staging:
        _instance = EnvConfig._(
          environment: AppEnvironment.staging,
          apiBaseUrl: envApiBaseUrl.isNotEmpty
              ? envApiBaseUrl
              : 'https://staging-api.sportsplatform.com/api/v1',
          googleMapsApiKey: 'STAGING_GOOGLE_MAPS_API_KEY_PLACEHOLDER',
          firebaseProjectId: 'sports-platform-staging',
          connectTimeoutMs: 15000,
          receiveTimeoutMs: 15000,
        );
        break;
      case AppEnvironment.prod:
        _instance = EnvConfig._(
          environment: AppEnvironment.prod,
          apiBaseUrl: envApiBaseUrl.isNotEmpty
              ? envApiBaseUrl
              : 'https://api.sportsplatform.com/api/v1',
          googleMapsApiKey: 'PROD_GOOGLE_MAPS_API_KEY_PLACEHOLDER',
          firebaseProjectId: 'sports-platform-prod',
          connectTimeoutMs: 10000,
          receiveTimeoutMs: 10000,
        );
        break;
    }
  }
}
