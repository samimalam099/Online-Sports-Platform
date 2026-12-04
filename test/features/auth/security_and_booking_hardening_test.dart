import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sports_platform/app/router/app_router.dart';
import 'package:sports_platform/app/router/app_routes.dart';
import 'package:sports_platform/core/constants/app_constants.dart';
import 'package:sports_platform/core/errors/app_exception.dart';
import 'package:sports_platform/core/network/api_client.dart';
import 'package:sports_platform/core/network/dio_client.dart';
import 'package:sports_platform/core/network/interceptors/auth_interceptor.dart';
import 'package:sports_platform/core/storage/secure_storage_service.dart';
import 'package:sports_platform/core/storage/storage_service.dart';
import 'package:sports_platform/features/admin/data/datasources/admin_remote_data_source.dart';
import 'package:sports_platform/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:sports_platform/features/auth/domain/entities/user_role.dart';
import 'package:sports_platform/features/coaches/data/datasources/coach_local_data_source.dart';
import 'package:sports_platform/features/coaches/data/datasources/coach_remote_data_source.dart';
import 'package:sports_platform/features/coaches/data/repositories/coach_booking_repository_impl.dart';
import 'package:sports_platform/features/coaches/domain/entities/coach_booking.dart';
import 'package:sports_platform/features/coaches/domain/entities/coach_enums.dart';

class _InMemorySecureStorage extends SecureStorageService {
  final Map<String, String> store = {};

  @override
  Future<void> write(String key, String value) async {
    store[key] = value;
  }

  @override
  Future<String?> read(String key) async => store[key];

  @override
  Future<void> delete(String key) async {
    store.remove(key);
  }

  @override
  Future<void> deleteAll() async {
    store.clear();
  }
}

class _FakeHttpAdapter implements HttpClientAdapter {
  final Future<ResponseBody> Function(RequestOptions options) handler;

  _FakeHttpAdapter(this.handler);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

class _FakeApiClient extends ApiClient {
  final dynamic Function(String path) onGet;

  _FakeApiClient(SecureStorageService storage, this.onGet)
      : super(DioClient(storage));

  @override
  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return onGet(path);
  }
}

class _FailingCoachRemoteDataSource implements CoachRemoteDataSource {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  @override
  Future<CoachBooking> createBooking({
    required String reservationId,
    required String userId,
    required String coachId,
    required String coachName,
    required String planId,
    required String planName,
    required String date,
    required String startTime,
    required String endTime,
    required String paymentId,
    required int amountInPaise,
    required int platformFeeInPaise,
    required int taxInPaise,
    required int totalAmountInPaise,
    required CoachingType coachingType,
    required String locationAddress,
  }) async {
    throw const ServerError(
      message: 'Coach bookings are unavailable until verified payment exists',
      statusCode: 503,
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AuthLocalDataSourceImpl token storage', () {
    test('stores tokens in secure storage only and purges SharedPreferences',
        () async {
      SharedPreferences.setMockInitialValues({
        AppConstants.authTokenKey: 'legacy_plain_access',
        AppConstants.refreshTokenKey: 'legacy_plain_refresh',
      });
      final prefs = await SharedPreferences.getInstance();
      final storage = StorageService(prefs);
      final secureStorage = _InMemorySecureStorage();
      final local = AuthLocalDataSourceImpl(
        secureStorage: secureStorage,
        storageService: storage,
      );

      await local.saveAccessToken('jwt_access_123');
      await local.saveRefreshToken('jwt_refresh_456');

      expect(secureStorage.store[AppConstants.authTokenKey], 'jwt_access_123');
      expect(
          secureStorage.store[AppConstants.refreshTokenKey], 'jwt_refresh_456');
      expect(prefs.getString(AppConstants.authTokenKey), isNull);
      expect(prefs.getString(AppConstants.refreshTokenKey), isNull);
      expect(await local.getAccessToken(), 'jwt_access_123');
      expect(await local.getRefreshToken(), 'jwt_refresh_456');
    });
  });

  group('AuthInterceptor single-flight refresh', () {
    test('concurrent 401s perform only one /auth/refresh and resolve both',
        () async {
      final secureStorage = _InMemorySecureStorage()
        ..store[AppConstants.authTokenKey] = 'expired_access'
        ..store[AppConstants.refreshTokenKey] = 'valid_refresh';

      var refreshCalls = 0;
      final adapter = _FakeHttpAdapter((options) async {
        if (options.path.contains('/auth/refresh')) {
          refreshCalls++;
          await Future<void>.delayed(const Duration(milliseconds: 20));
          return ResponseBody.fromString(
            jsonEncode({
              'accessToken': 'fresh_access',
              'refreshToken': 'fresh_refresh',
            }),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        }

        final authHeader = options.headers['Authorization'];
        if (authHeader == 'Bearer fresh_access') {
          return ResponseBody.fromString(
            jsonEncode({'ok': true, 'path': options.path}),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        }

        return ResponseBody.fromString(
          jsonEncode({'message': 'Unauthorized'}),
          401,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

      final dio = Dio(BaseOptions(baseUrl: 'https://api.example.com/api/v1'));
      dio.httpClientAdapter = adapter;
      dio.interceptors.add(
        AuthInterceptor(
          secureStorage,
          dioFactory: (opts) => Dio(opts)..httpClientAdapter = adapter,
        ),
      );

      final responses = await Future.wait([
        dio.get('/wallet'),
        dio.get('/bookings'),
      ]);

      expect(refreshCalls, 1);
      expect(responses[0].statusCode, 200);
      expect(responses[1].statusCode, 200);
      expect(secureStorage.store[AppConstants.authTokenKey], 'fresh_access');
      expect(secureStorage.store[AppConstants.refreshTokenKey], 'fresh_refresh');
    });

    test('refresh failure clears tokens and triggers onSessionExpired once',
        () async {
      final secureStorage = _InMemorySecureStorage()
        ..store[AppConstants.authTokenKey] = 'expired_access'
        ..store[AppConstants.refreshTokenKey] = 'bad_refresh';

      var sessionExpiredCalls = 0;
      final adapter = _FakeHttpAdapter((options) async {
        return ResponseBody.fromString(
          jsonEncode({'message': 'Unauthorized'}),
          401,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

      final dio = Dio(BaseOptions(baseUrl: 'https://api.example.com/api/v1'));
      dio.httpClientAdapter = adapter;
      dio.interceptors.add(
        AuthInterceptor(
          secureStorage,
          onSessionExpired: () async {
            sessionExpiredCalls++;
          },
          dioFactory: (opts) => Dio(opts)..httpClientAdapter = adapter,
        ),
      );

      await expectLater(
        () => dio.get('/wallet'),
        throwsA(isA<DioException>()),
      );

      expect(sessionExpiredCalls, 1);
      expect(secureStorage.store.containsKey(AppConstants.authTokenKey), isFalse);
      expect(
          secureStorage.store.containsKey(AppConstants.refreshTokenKey), isFalse);
    });
  });

  group('AdminRemoteDataSourceImpl role verification', () {
    test('returns null for non-admin user instead of elevating to SuperAdmin',
        () async {
      final storage = _InMemorySecureStorage();
      final remote = AdminRemoteDataSourceImpl(
        _FakeApiClient(
          storage,
          (_) => {
            'data': {
              'id': 'u_player_1',
              'name': 'Player One',
              'email': 'player@example.com',
              'role': 'PLAYER',
            }
          },
        ),
      );

      final admin = await remote.getCurrentAdminUser();
      expect(admin, isNull);
    });

    test('returns AdminUser only when /auth/me reports ADMIN role', () async {
      final storage = _InMemorySecureStorage();
      final remote = AdminRemoteDataSourceImpl(
        _FakeApiClient(
          storage,
          (_) => {
            'data': {
              'id': 'u_admin_1',
              'name': 'Platform Admin',
              'email': 'admin@example.com',
              'role': 'ADMIN',
            }
          },
        ),
      );

      final admin = await remote.getCurrentAdminUser();
      expect(admin, isNotNull);
      expect(admin!.id, 'u_admin_1');
    });
  });

  group('CoachBookingRepositoryImpl fail-closed behavior', () {
    test('propagates remote 503 error instead of fabricating local booking',
        () async {
      final repo = CoachBookingRepositoryImpl(
        _FailingCoachRemoteDataSource(),
        CoachLocalDataSource(),
      );

      await expectLater(
        () => repo.createCoachBooking(
          reservationId: 'res_1',
          userId: 'u_1',
          coachId: 'c_1',
          coachName: 'Coach',
          pricingPlanId: 'plan_1',
          coachingType: CoachingType.oneToOne,
          sportId: 'cricket',
          sportName: 'Cricket',
          date: '2026-12-10',
          startTime: '10:00',
          endTime: '11:00',
          paymentId: 'pay_1',
          amountInPaise: 100000,
          platformFeeInPaise: 2000,
          taxInPaise: 18360,
          totalAmountInPaise: 120360,
        ),
        throwsA(isA<ServerError>()),
      );
    });
  });

  group('Role route protection', () {
    test('redirects non-privileged users away from protected dashboards', () {
      expect(
        unauthorizedRoleRedirect(loc: AppRoutes.admin, role: UserRole.player),
        AppRoutes.home,
      );
      expect(
        unauthorizedRoleRedirect(
            loc: AppRoutes.coachDashboard, role: UserRole.player),
        AppRoutes.home,
      );
      expect(
        unauthorizedRoleRedirect(
            loc: AppRoutes.groundOwnerDashboard, role: UserRole.coach),
        AppRoutes.coachDashboard,
      );
      expect(
        unauthorizedRoleRedirect(
            loc: AppRoutes.organizerEvents, role: UserRole.player),
        AppRoutes.home,
      );
      expect(
        unauthorizedRoleRedirect(
            loc: AppRoutes.coachDashboard, role: UserRole.coach),
        isNull,
      );
      expect(
        unauthorizedRoleRedirect(
            loc: AppRoutes.adminUsers, role: UserRole.admin),
        isNull,
      );
    });
  });
}
