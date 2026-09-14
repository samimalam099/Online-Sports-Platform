import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sports_platform/app/app.dart';
import 'package:sports_platform/app/config/app_environment.dart';
import 'package:sports_platform/app/config/env_config.dart';
import 'package:sports_platform/core/providers/core_providers.dart';
import 'package:sports_platform/core/storage/storage_service.dart';

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    EnvConfig.initialize(environment: AppEnvironment.dev);
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('SportsPlatformApp initializes and renders Onboarding screen',
      (WidgetTester tester) async {
    final storageService = await StorageService.init();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          storageServiceProvider.overrideWithValue(storageService),
        ],
        child: const SportsPlatformApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Find Your Game'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
  });
}
