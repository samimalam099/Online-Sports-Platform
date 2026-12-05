import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/app/config/app_environment.dart';
import 'package:sports_platform/app/config/env_config.dart';

void main() {
  test('development uses a local backend and never falls back to production',
      () {
    EnvConfig.initialize(environment: AppEnvironment.dev);

    expect(
        EnvConfig.instance.apiBaseUrl, isNot(EnvConfig.productionApiBaseUrl));
    expect(
      EnvConfig.devFallbackUrls,
      isNot(contains(EnvConfig.productionApiBaseUrl)),
    );
  });

  test('production defaults to the production API', () {
    EnvConfig.initialize(environment: AppEnvironment.prod);

    expect(EnvConfig.instance.apiBaseUrl, EnvConfig.productionApiBaseUrl);
  });
}
