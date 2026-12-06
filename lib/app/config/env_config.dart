import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb, kReleaseMode;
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
    'http://10.0.2.2:3000/api/v1',
    'http://localhost:3000/api/v1',
    'http://127.0.0.1:3000/api/v1',
  ];
  static const String productionApiBaseUrl = 'https://api.playxera.in/api/v1';

  static void initialize({required AppEnvironment environment}) {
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

    String cleanEnv(String key) {
      if (!dotenv.isInitialized) return '';
      final val = (dotenv.env[key] ?? '').trim();
      return val.startsWith('your_') ? '' : val;
    }

    final envWebClientId = cleanEnv('GOOGLE_WEB_CLIENT_ID');
    final envServerClientId = cleanEnv('GOOGLE_SERVER_CLIENT_ID');
    final effectiveWebClientId = dartDefineWebClientId.isNotEmpty
        ? dartDefineWebClientId
        : envWebClientId;
    final serverClientId = dartDefineServerClientId.isNotEmpty
        ? dartDefineServerClientId
        : (envServerClientId.isNotEmpty ? envServerClientId : effectiveWebClientId);

    final envMapsKey = cleanEnv('GOOGLE_MAPS_API_KEY');
    final mapsApiKey = dartDefineMapsKey.isNotEmpty ? dartDefineMapsKey : envMapsKey;

    final fbProjectId = dotenv.isInitialized
        ? (dotenv.env['FIREBASE_PROJECT_ID'] ?? '')
        : '';

    String defaultApiUrl() {
      switch (environment) {
        case AppEnvironment.dev:
          final host = !kIsWeb && Platform.isAndroid ? '10.0.2.2' : 'localhost';
          return 'http://$host:3000/api/v1';
        case AppEnvironment.staging:
        case AppEnvironment.prod:
          return productionApiBaseUrl;
      }
    }

    final envApiUrl =
        dotenv.isInitialized ? (dotenv.env['API_BASE_URL'] ?? '').trim() : '';
    final isLocalEnvUrl = envApiUrl.contains('localhost') ||
        envApiUrl.contains('127.0.0.1') ||
        envApiUrl.contains('10.0.2.2') ||
        envApiUrl.startsWith('http://192.168.') ||
        envApiUrl.startsWith('http://10.');

    final String effectiveApiUrl;
    if (dartDefineUrl.isNotEmpty) {
      effectiveApiUrl = dartDefineUrl;
    } else if (kReleaseMode || environment == AppEnvironment.prod) {
      // Release APK builds must always connect to the production API backend
      effectiveApiUrl = productionApiBaseUrl;
    } else if (environment == AppEnvironment.dev) {
      // Development mode must always connect to the local backend
      effectiveApiUrl = isLocalEnvUrl ? envApiUrl : defaultApiUrl();
    } else {
      effectiveApiUrl = envApiUrl.isNotEmpty ? envApiUrl : defaultApiUrl();
    }

    final apiBaseUrl = environment == AppEnvironment.prod
        ? (envApiUrl.isNotEmpty ? envApiUrl : productionApiBaseUrl)
        : effectiveApiUrl;

    switch (environment) {
      case AppEnvironment.dev:
        _instance = EnvConfig._(
          environment: AppEnvironment.dev,
          apiBaseUrl: apiBaseUrl,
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
          apiBaseUrl: apiBaseUrl,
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
          apiBaseUrl: apiBaseUrl,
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
