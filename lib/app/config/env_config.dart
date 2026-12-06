import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb, kReleaseMode;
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
    'http://10.0.2.2:3000/api/v1',
    'http://localhost:3000/api/v1',
    'http://127.0.0.1:3000/api/v1',
  ];
  static const String productionApiBaseUrl = 'https://api.playxera.in/api/v1';

  static void initialize({required AppEnvironment environment}) {
    // Priority: 1. dart-define / --dart-define-from-file=.env, 2. Platform default
    const String dartDefineUrl = String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: '',
    );
    const String dartDefineMapsKey = String.fromEnvironment(
      'GOOGLE_MAPS_API_KEY',
      defaultValue: '',
    );
    const String dartDefineWebClientId = String.fromEnvironment(
      'GOOGLE_WEB_CLIENT_ID',
      defaultValue: '',
    );
    const String dartDefineServerClientId = String.fromEnvironment(
      'GOOGLE_SERVER_CLIENT_ID',
      defaultValue: '',
    );
    const String dartDefineFbProjectId = String.fromEnvironment(
      'FIREBASE_PROJECT_ID',
      defaultValue: '',
    );

    String cleanDefine(String raw) {
      final val = raw.trim();
      return val.startsWith('your_') ? '' : val;
    }

    const defaultWebClientId =
        '458117110733-arhk70cft90590kgelfeoum56ec76q5n.apps.googleusercontent.com';
    final cleanedWebClientId = cleanDefine(dartDefineWebClientId);
    final effectiveWebClientId =
        cleanedWebClientId.isNotEmpty ? cleanedWebClientId : defaultWebClientId;
    final cleanedServerClientId = cleanDefine(dartDefineServerClientId);
    final serverClientId = cleanedServerClientId.isNotEmpty
        ? cleanedServerClientId
        : effectiveWebClientId;

    final mapsApiKey = cleanDefine(dartDefineMapsKey);
    final fbProjectId = dartDefineFbProjectId.trim().isNotEmpty
        ? dartDefineFbProjectId.trim()
        : 'play-ccbd7';

    String defaultApiUrl() {
      switch (environment) {
        case AppEnvironment.dev:
          if (kIsWeb &&
              (Uri.base.host == 'localhost' || Uri.base.host == '127.0.0.1')) {
            return 'http://localhost:3000/api/v1';
          }
          final host = !kIsWeb && Platform.isAndroid ? '10.0.2.2' : 'localhost';
          return 'http://$host:3000/api/v1';
        case AppEnvironment.staging:
        case AppEnvironment.prod:
          return productionApiBaseUrl;
      }
    }

    final cleanUrl = dartDefineUrl.trim();
    final String effectiveApiUrl;
    if (cleanUrl.isNotEmpty) {
      effectiveApiUrl = (!kIsWeb && Platform.isAndroid && cleanUrl.contains('localhost'))
          ? cleanUrl.replaceAll('localhost', '10.0.2.2')
          : cleanUrl;
    } else if (kReleaseMode || environment == AppEnvironment.prod) {
      effectiveApiUrl = productionApiBaseUrl;
    } else {
      effectiveApiUrl = defaultApiUrl();
    }

    switch (environment) {
      case AppEnvironment.dev:
        _instance = EnvConfig._(
          environment: AppEnvironment.dev,
          apiBaseUrl: effectiveApiUrl,
          googleMapsApiKey: mapsApiKey,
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
          apiBaseUrl: effectiveApiUrl,
          googleMapsApiKey: mapsApiKey,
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
          apiBaseUrl: effectiveApiUrl,
          googleMapsApiKey: mapsApiKey,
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
