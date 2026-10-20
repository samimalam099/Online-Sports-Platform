import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/config/app_environment.dart';
import 'app/config/env_config.dart';
import 'core/providers/core_providers.dart';
import 'core/storage/storage_service.dart';
import 'core/utils/logger.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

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

  // Initialize Environment Configuration
  EnvConfig.initialize(environment: AppEnvironment.dev);

  // Initialize Storage Service
  final storageService = await StorageService.init();

  AppLogger.info(
      'Starting Sports Platform app in ${EnvConfig.instance.environment.name} mode');
  AppLogger.info('API Base URL: ${EnvConfig.instance.apiBaseUrl}');

  runApp(
    ProviderScope(
      overrides: [
        storageServiceProvider.overrideWithValue(storageService),
      ],
      child: const SportsPlatformApp(),
    ),
  );
}
