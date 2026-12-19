import 'dart:async';
import 'dart:ui';
import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';

import 'app/app.dart';
import 'app/config/app_environment.dart';
import 'app/config/env_config.dart';
import 'core/providers/core_providers.dart';
import 'core/storage/storage_service.dart';
import 'core/utils/logger.dart';
import 'firebase_options.dart';
import 'features/notifications/presentation/providers/notification_providers.dart';

Future<void> main() async {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );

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

    // Filter non-fatal image-asset network warnings and log framework errors safely
    FlutterError.onError = (FlutterErrorDetails details) {
      final msg = details.exception.toString();
      if (details.library == 'image resource service' ||
          msg.contains('images.unsplash.com')) {
        return;
      }
      AppLogger.error(
        'Flutter framework error: ${details.exception}',
        tag: 'CRASH_GUARD',
        error: details.exception,
        stackTrace: details.stack,
      );
    };

    // Global Unhandled Async/Platform Error Handler
    PlatformDispatcher.instance.onError = (error, stack) {
      final msg = error.toString();
      if (msg.contains('images.unsplash.com')) {
        return true;
      }
      AppLogger.error(
        'Unhandled platform/async error: $error',
        tag: 'CRASH_GUARD',
        error: error,
        stackTrace: stack,
      );
      return !kReleaseMode;
    };

    // Initialize Firebase (Safe fallback with timeout so LaunchTheme never hangs)
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        ).timeout(const Duration(seconds: 4));
        AppLogger.info('Firebase initialized successfully');
      } else {
        AppLogger.info('Firebase already initialized');
      }
    } catch (e) {
      AppLogger.warning('Firebase initialization skipped/fallback: $e');
    }

    // Initialize Environment Configuration (via --dart-define-from-file=.env or kReleaseMode default)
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

    runApp(
      UncontrolledProviderScope(
        container: container,
        child: const SportsPlatformApp(),
      ),
    );

    // Initialize Push Notifications after first frame so splash never stalls
    unawaited(
      Future.microtask(() async {
        try {
          final pushService = container.read(pushNotificationServiceProvider);
          await pushService.initialize();
        } catch (e) {
          AppLogger.warning('Push notification initialization skipped: $e');
        }
      }),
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
