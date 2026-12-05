import 'dart:async';
import 'dart:ui';
import 'package:flutter/foundation.dart' show kReleaseMode;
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
import 'features/payments/presentation/utils/upi_utils.dart';
import 'firebase_options.dart';
import 'features/notifications/presentation/providers/notification_providers.dart';

Future<void> main() async {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();

    // Load environment variables (.env file)
    try {
      await dotenv.load(fileName: '.env');
      AppLogger.info('.env configuration loaded successfully');
    } catch (e) {
      AppLogger.warning('No .env file found or failed to load, fallback used: $e');
    }

    // Load saved merchant UPI settings
    try {
      await UpiUtils.loadPersistedMerchantVpa();
    } catch (_) {}

    // Global Widget Render Error Boundary - Prevents red screen of death
    ErrorWidget.builder = (FlutterErrorDetails details) {
      final isDev = EnvConfig.instance.environment == AppEnvironment.dev;
      return Material(
        color: Colors.transparent,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline_rounded, color: Colors.orange, size: 36),
                const SizedBox(height: 8),
                const Text(
                  'Something went wrong displaying this view.',
                  style: TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w600),
                  textAlign: TextAlign.center,
                ),
                if (isDev) ...[
                  const SizedBox(height: 6),
                  Text(
                    details.exception.toString(),
                    style: const TextStyle(fontSize: 10, color: Colors.redAccent),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    };

    // Filter non-fatal offline warnings and log framework errors safely
    FlutterError.onError = (FlutterErrorDetails details) {
      final msg = details.exception.toString();
      if (msg.contains('Failed host lookup') ||
          msg.contains('images.unsplash.com') ||
          details.library == 'image resource service') {
        return;
      }
      AppLogger.error(
        'Flutter framework error: ${details.exception}',
        tag: 'CRASH_GUARD',
        error: details.exception,
        stackTrace: details.stack,
      );
    };

    // Global Unhandled Async/Platform Error Handler - Returns true so app NEVER crashes
    PlatformDispatcher.instance.onError = (error, stack) {
      final msg = error.toString();
      if (msg.contains('Failed host lookup') ||
          msg.contains('images.unsplash.com')) {
        return true;
      }
      AppLogger.error(
        'Unhandled platform/async error: $error',
        tag: 'CRASH_GUARD',
        error: error,
        stackTrace: stack,
      );
      // Returning true prevents the OS from killing the app process
      return true;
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
    const buildEnvironment =
        String.fromEnvironment('APP_ENV', defaultValue: '');
    final envName = kReleaseMode ? 'prod' : buildEnvironment.toLowerCase();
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
  }, (error, stackTrace) {
    AppLogger.error(
      'Uncaught zone error: $error',
      tag: 'ZONE_GUARD',
      error: error,
      stackTrace: stackTrace,
    );
  });
}
