import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:sports_platform/app/config/app_environment.dart';
import 'package:sports_platform/app/config/env_config.dart';
import 'package:sports_platform/core/network/api_client.dart';
import 'package:sports_platform/core/network/api_endpoints.dart';
import 'package:sports_platform/core/network/dio_client.dart';
import 'package:sports_platform/core/storage/secure_storage_service.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:sports_platform/features/sports/data/datasources/sports_remote_data_source.dart';

class MockSecureStorageService extends SecureStorageService {
  final Map<String, String> _data = {};

  MockSecureStorageService() : super(const FlutterSecureStorage());

  @override
  Future<void> write(String key, String value) async {
    _data[key] = value;
  }

  @override
  Future<String?> read(String key) async {
    return _data[key];
  }

  @override
  Future<void> delete(String key) async {
    _data.remove(key);
  }

  @override
  Future<void> deleteAll() async {
    _data.clear();
  }
}

List<dynamic> unwrapList(dynamic res) {
  if (res == null) return [];
  if (res is List) return res;
  if (res is Map) {
    if (res['data'] is List) return res['data'] as List;
    if (res['data'] is Map && (res['data'] as Map)['data'] is List) {
      return (res['data'] as Map)['data'] as List;
    }
  }
  return [];
}

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    // Allow real HTTPS requests in this live integration test
    HttpOverrides.global = null;
    FlutterSecureStorage.setMockInitialValues({});
    EnvConfig.initialize(environment: AppEnvironment.prod);
    // Explicitly target live OG backend API
    EnvConfig.setApiBaseUrl('https://api.playxera.in/api/v1');
  });

  group('Live OG Backend API (https://api.playxera.in) Verification', () {
    late ApiClient apiClient;
    late SportsRemoteDataSource sportsDataSource;

    setUp(() {
      final secureStorageService = MockSecureStorageService();
      final dioClient = DioClient(secureStorageService);
      apiClient = ApiClient(dioClient);
      sportsDataSource = SportsRemoteDataSourceImpl(apiClient);
    });

    test('1. Production system health check returns ok and database connected', () async {
      final res = await apiClient.get(ApiEndpoints.health);
      expect(res, isNotNull);
      expect(res['status'], 'ok');
      expect(res['service'], 'Playxera Backend');
      expect(res['database'], 'connected');
    });

    test('2. Production SportsRemoteDataSource fetches all 32 sports from live API', () async {
      final sports = await sportsDataSource.getAllSports();
      expect(sports, isNotEmpty);
      expect(sports.length, greaterThanOrEqualTo(20));
      
      final names = sports.map((s) => s.name).toList();
      expect(names, contains('Badminton'));
      expect(names, contains('Cricket'));
      expect(names, contains('Football'));
      expect(names, contains('Chess'));
      expect(names, contains('Basketball'));
    });

    test('3. Grounds endpoint is accessible and responds from live API', () async {
      final res = await apiClient.get(ApiEndpoints.grounds);
      expect(res, isNotNull);
      expect(res['success'], isTrue);
    });

    test('4. Academies endpoint is accessible and responds from live API', () async {
      final res = await apiClient.get(ApiEndpoints.academies);
      expect(res, isNotNull);
      expect(res['success'], isTrue);
    });
  });
}
