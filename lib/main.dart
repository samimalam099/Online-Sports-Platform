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
