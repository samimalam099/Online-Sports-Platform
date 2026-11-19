import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'app/app.dart';
import 'app/config/app_environment.dart';
import 'app/config/env_config.dart';
import 'core/providers/core_providers.dart';
import 'core/storage/storage_service.dart';
import 'core/utils/logger.dart';
import 'firebase_options.dart';
import 'features/notifications/presentation/providers/notification_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables (.env file)
  try {
    await dotenv.load(fileName: '.env');
    AppLogger.info('.env configuration loaded successfully');
  } catch (e) {
    AppLogger.warning('No .env file found or failed to load, fallback used: $e');
  }

  // Filter out non-fatal offline image/map tile DNS resolution warnings from flooding debug output
  FlutterError.onError = (FlutterErrorDetails details) {
    final msg = details.exception.toString();
    if (msg.contains('Failed host lookup') ||
        msg.contains('images.unsplash.com') ||
        details.library == 'image resource service') {
      return;
    }
    FlutterError.presentError(details);
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    final msg = error.toString();
    if (msg.contains('Failed host lookup') ||
        msg.contains('images.unsplash.com')) {
      return true;
    }
    return false;
  };

  // Initialize Firebase (Safe fallback for all environments)
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    AppLogger.info('Firebase initialized successfully');
  } catch (e) {
    AppLogger.warning('Firebase initialization skipped/fallback: $e');
  }

  // Initialize Environment Configuration
  final envName = dotenv.env['APP_ENV']?.toLowerCase();
  final environment = envName == 'prod' || envName == 'production'
      ? AppEnvironment.prod
      : (envName == 'staging' ? AppEnvironment.staging : AppEnvironment.dev);
  EnvConfig.initialize(environment: environment);

  // Initialize Storage Service
  final storageService = await StorageService.init();

  AppLogger.info(
      'Starting Sports Platform app in ${EnvConfig.instance.environment.name} mode');
  AppLogger.info('API Base URL: ${EnvConfig.instance.apiBaseUrl}');

  final container = ProviderContainer(
    overrides: [
      storageServiceProvider.overrideWithValue(storageService),
    ],
  );

  // Initialize Push Notifications
  try {
    final pushService = container.read(pushNotificationServiceProvider);
    await pushService.initialize();
  } catch (e) {
    AppLogger.warning('Push notification initialization skipped: $e');
  }

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const SportsPlatformApp(),
    ),
  );
}
