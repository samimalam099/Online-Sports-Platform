import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'app_environment.dart';

class EnvConfig {
  final AppEnvironment environment;
  String apiBaseUrl;
  final String googleMapsApiKey;
  final String firebaseProjectId;
  final String googleWebClientId;
  final int connectTimeoutMs;
  final int receiveTimeoutMs;

  EnvConfig._({
    required this.environment,
    required this.apiBaseUrl,
    required this.googleMapsApiKey,
    required this.firebaseProjectId,
    required this.googleWebClientId,
    required this.connectTimeoutMs,
    required this.receiveTimeoutMs,
  });

  static EnvConfig? _instance;

  static EnvConfig get instance {
    if (_instance == null) {
      initialize(environment: AppEnvironment.dev);
    }
    return _instance!;
  }

  static void setApiBaseUrl(String newUrl) {
    instance.apiBaseUrl = newUrl;
  }

  static const List<String> devFallbackUrls = [
    'https://api.playxera.in/api/v1',
    'http://172.16.178.43:3000/api/v1',
    'http://10.0.2.2:3000/api/v1',
    'http://localhost:3000/api/v1',
    'http://127.0.0.1:3000/api/v1',
  ];

  static void initialize({required AppEnvironment environment}) {
    // Priority: 1. dotenv (.env file), 2. dart-define (command line), 3. Platform default
    final String dotenvUrl =
        dotenv.isInitialized ? (dotenv.env['API_BASE_URL'] ?? '') : '';
    const String dartDefineUrl = String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: '',
    );

    final resolvedApiUrl = dotenvUrl.isNotEmpty
        ? dotenvUrl
        : (dartDefineUrl.isNotEmpty ? dartDefineUrl : '');

    final webClientId =
        dotenv.isInitialized ? (dotenv.env['GOOGLE_WEB_CLIENT_ID'] ?? '') : '';
    final mapsApiKey =
        dotenv.isInitialized ? (dotenv.env['GOOGLE_MAPS_API_KEY'] ?? '') : '';
    final fbProjectId = dotenv.isInitialized
        ? (dotenv.env['FIREBASE_PROJECT_ID'] ?? 'play-ccbd7')
        : 'play-ccbd7';

    switch (environment) {
      case AppEnvironment.dev:
        final defaultDevUrl = (!kIsWeb && Platform.isAndroid)
            ? 'http://10.0.2.2:3000/api/v1'
            : 'http://localhost:3000/api/v1';

        String finalDevUrl = resolvedApiUrl.isNotEmpty ? resolvedApiUrl : defaultDevUrl;
        if (!kIsWeb && Platform.isAndroid && finalDevUrl.contains('localhost')) {
          finalDevUrl = finalDevUrl.replaceAll('localhost', '10.0.2.2');
        }

        _instance = EnvConfig._(
          environment: AppEnvironment.dev,
          apiBaseUrl: finalDevUrl,
          googleMapsApiKey: mapsApiKey.isNotEmpty ? mapsApiKey : 'DEV_GOOGLE_MAPS_API_KEY_PLACEHOLDER',
          firebaseProjectId: fbProjectId,
          googleWebClientId: webClientId,
          connectTimeoutMs: 15000,
          receiveTimeoutMs: 15000,
        );
        break;
      case AppEnvironment.staging:
        _instance = EnvConfig._(
          environment: AppEnvironment.staging,
          apiBaseUrl: resolvedApiUrl.isNotEmpty
              ? resolvedApiUrl
              : 'https://api.playxera.in/api/v1',
          googleMapsApiKey: mapsApiKey.isNotEmpty ? mapsApiKey : 'STAGING_GOOGLE_MAPS_API_KEY_PLACEHOLDER',
          firebaseProjectId: fbProjectId,
          googleWebClientId: webClientId,
          connectTimeoutMs: 15000,
          receiveTimeoutMs: 15000,
        );
        break;
      case AppEnvironment.prod:
        _instance = EnvConfig._(
          environment: AppEnvironment.prod,
          apiBaseUrl: resolvedApiUrl.isNotEmpty
              ? resolvedApiUrl
              : 'https://api.playxera.in/api/v1',
          googleMapsApiKey: mapsApiKey.isNotEmpty ? mapsApiKey : 'PROD_GOOGLE_MAPS_API_KEY_PLACEHOLDER',
          firebaseProjectId: fbProjectId,
          googleWebClientId: webClientId,
          connectTimeoutMs: 10000,
          receiveTimeoutMs: 10000,
        );
        break;
    }
  }
}
