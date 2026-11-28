import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sports_platform/app/app.dart';
import 'package:sports_platform/app/config/app_environment.dart';
import 'package:sports_platform/app/config/env_config.dart';
import 'package:sports_platform/core/providers/core_providers.dart';
import 'package:sports_platform/core/storage/storage_service.dart';
import 'package:sports_platform/core/utils/result.dart';
import 'package:sports_platform/features/auth/domain/entities/user_entity.dart';
import 'package:sports_platform/features/auth/domain/repositories/auth_repository.dart';
import 'package:sports_platform/features/auth/presentation/providers/auth_notifier.dart';

class MockAuthRepository implements AuthRepository {
  @override
  Future<Result<UserEntity?>> getCurrentUser() async => Result.success(null);

  @override
  Future<bool> isAuthenticated() async => false;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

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
          authRepositoryProvider.overrideWithValue(MockAuthRepository()),
        ],
        child: const SportsPlatformApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byType(SportsPlatformApp), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
  });
}
