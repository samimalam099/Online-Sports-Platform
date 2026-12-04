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
  final String googleServerClientId;
  final int connectTimeoutMs;
  final int receiveTimeoutMs;

  EnvConfig._({
    required this.environment,
    required this.apiBaseUrl,
    required this.googleMapsApiKey,
    required this.firebaseProjectId,
    required this.googleWebClientId,
    required this.googleServerClientId,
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
    final explicitServerClientId =
        dotenv.isInitialized ? (dotenv.env['GOOGLE_SERVER_CLIENT_ID'] ?? '') : '';
    const defaultWebClientId =
        '458117110733-arhk70cft90590kgelfeoum56ec76q5n.apps.googleusercontent.com';
    final effectiveWebClientId =
        webClientId.isNotEmpty ? webClientId : defaultWebClientId;
    final serverClientId = explicitServerClientId.isNotEmpty
        ? explicitServerClientId
        : effectiveWebClientId;
    final mapsApiKey =
        dotenv.isInitialized ? (dotenv.env['GOOGLE_MAPS_API_KEY'] ?? '') : '';
    final fbProjectId = dotenv.isInitialized
        ? (dotenv.env['FIREBASE_PROJECT_ID'] ?? 'play-ccbd7')
        : 'play-ccbd7';

    String resolveTargetUrl(String rawUrl, String defaultUrl) {
      String url = rawUrl.isNotEmpty ? rawUrl : defaultUrl;
      if (kIsWeb && (Uri.base.host == 'localhost' || Uri.base.host == '127.0.0.1')) {
        // In local Chrome web debug, connect to local backend to prevent remote Cloudflare CORS preflight block
        if (dartDefineUrl.isEmpty && (dotenvUrl.isEmpty || dotenvUrl.contains('api.playxera.in'))) {
          url = 'http://localhost:3000/api/v1';
        }
      } else if (!kIsWeb && Platform.isAndroid && url.contains('localhost')) {
        url = url.replaceAll('localhost', '10.0.2.2');
      }
      return url;
    }

    switch (environment) {
      case AppEnvironment.dev:
        _instance = EnvConfig._(
          environment: AppEnvironment.dev,
          apiBaseUrl: resolveTargetUrl(resolvedApiUrl, 'https://api.playxera.in/api/v1'),
          googleMapsApiKey: mapsApiKey.isNotEmpty ? mapsApiKey : 'DEV_GOOGLE_MAPS_API_KEY_PLACEHOLDER',
          firebaseProjectId: fbProjectId,
          googleWebClientId: effectiveWebClientId,
          googleServerClientId: serverClientId,
          connectTimeoutMs: 15000,
          receiveTimeoutMs: 15000,
        );
        break;
      case AppEnvironment.staging:
        _instance = EnvConfig._(
          environment: AppEnvironment.staging,
          apiBaseUrl: resolveTargetUrl(resolvedApiUrl, 'https://api.playxera.in/api/v1'),
          googleMapsApiKey: mapsApiKey.isNotEmpty ? mapsApiKey : 'STAGING_GOOGLE_MAPS_API_KEY_PLACEHOLDER',
          firebaseProjectId: fbProjectId,
          googleWebClientId: effectiveWebClientId,
          googleServerClientId: serverClientId,
          connectTimeoutMs: 15000,
          receiveTimeoutMs: 15000,
        );
        break;
      case AppEnvironment.prod:
        _instance = EnvConfig._(
          environment: AppEnvironment.prod,
          apiBaseUrl: resolveTargetUrl(resolvedApiUrl, 'https://api.playxera.in/api/v1'),
          googleMapsApiKey: mapsApiKey.isNotEmpty ? mapsApiKey : 'PROD_GOOGLE_MAPS_API_KEY_PLACEHOLDER',
          firebaseProjectId: fbProjectId,
          googleWebClientId: effectiveWebClientId,
          googleServerClientId: serverClientId,
          connectTimeoutMs: 10000,
          receiveTimeoutMs: 10000,
        );
        break;
    }
  }
}
