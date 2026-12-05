import 'dart:async';
import 'package:dio/dio.dart';
import '../../constants/app_constants.dart';
import '../../storage/secure_storage_service.dart';

class AuthInterceptor extends Interceptor {
  final SecureStorageService _secureStorage;
  final Future<void> Function()? _onSessionExpired;
  final Dio Function(BaseOptions)? _dioFactory;
  Future<String?>? _refreshInFlight;

  AuthInterceptor(
    this._secureStorage, {
    Future<void> Function()? onSessionExpired,
    Dio Function(BaseOptions)? dioFactory,
  })  : _onSessionExpired = onSessionExpired,
        _dioFactory = dioFactory;

  Dio _buildDio(BaseOptions options) =>
      _dioFactory?.call(options) ?? Dio(options);

  Map<String, dynamic> _unwrap(dynamic res) {
    if (res is! Map) return {};
    var cur = Map<String, dynamic>.from(res);
    while (cur.containsKey('data') && cur['data'] is Map) {
      cur = Map<String, dynamic>.from(cur['data'] as Map);
    }
    return cur;
  }

  Future<void> _clearSession() async {
    await _secureStorage.delete(AppConstants.authTokenKey);
    await _secureStorage.delete(AppConstants.refreshTokenKey);
    if (_onSessionExpired != null) {
      try {
        await _onSessionExpired();
      } catch (_) {}
    }
  }

  Future<String?> _refreshAccessToken(RequestOptions failedOptions) {
    final existing = _refreshInFlight;
    if (existing != null) {
      return existing;
    }

    final completer = Completer<String?>();
    _refreshInFlight = completer.future;

    () async {
      try {
        final refreshToken =
            await _secureStorage.read(AppConstants.refreshTokenKey);
        if (refreshToken == null || refreshToken.isEmpty) {
          await _clearSession();
          completer.complete(null);
          return;
        }

        final rawBase = failedOptions.baseUrl.replaceAll(RegExp(r'/+$'), '');
        final refreshDio = _buildDio(BaseOptions(
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
          sendTimeout: const Duration(seconds: 15),
          headers: {'Content-Type': 'application/json'},
        ));

        final response = await refreshDio.post(
          '$rawBase/auth/refresh',
          data: {'refreshToken': refreshToken},
        );

        if (response.statusCode == 200 && response.data != null) {
          final data = _unwrap(response.data);
          final newAccessToken = data['accessToken'] as String?;
          final newRefreshToken = data['refreshToken'] as String?;

          if (newAccessToken != null && newAccessToken.isNotEmpty) {
            await _secureStorage.write(
                AppConstants.authTokenKey, newAccessToken);
            if (newRefreshToken != null && newRefreshToken.isNotEmpty) {
              await _secureStorage.write(
                  AppConstants.refreshTokenKey, newRefreshToken);
            }
            completer.complete(newAccessToken);
            return;
          }
        }

        // Only clear session when refresh endpoint conclusively rejects the token
        if (response.statusCode == 401 || response.statusCode == 403) {
          await _clearSession();
        }
        completer.complete(null);
      } on DioException catch (e) {
        final code = e.response?.statusCode;
        // Preserve session on transient offline/timeout/5xx errors; clear only on 401/403
        if (code == 401 || code == 403) {
          await _clearSession();
        }
        completer.complete(null);
      } catch (_) {
        completer.complete(null);
      } finally {
        if (identical(_refreshInFlight, completer.future)) {
          _refreshInFlight = null;
        }
      }
    }();

    return completer.future;
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _secureStorage.read(AppConstants.authTokenKey);
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final isRetry = err.requestOptions.extra.containsKey('isRetry');
    final isRefreshCall = err.requestOptions.path.contains('/auth/refresh');
    if (err.response?.statusCode == 401 && !isRetry && !isRefreshCall) {
      final newAccessToken = await _refreshAccessToken(err.requestOptions);
      if (newAccessToken != null && newAccessToken.isNotEmpty) {
        final rawBase =
            err.requestOptions.baseUrl.replaceAll(RegExp(r'/+$'), '');
        final retryOptions = err.requestOptions;
        final retryUrl = retryOptions.path.startsWith('http')
            ? retryOptions.path
            : '$rawBase/${retryOptions.path.startsWith('/') ? retryOptions.path.substring(1) : retryOptions.path}';

        try {
          final retryDio = _buildDio(BaseOptions(
            headers: {'Content-Type': 'application/json'},
          ));
          final retryResponse = await retryDio.request(
            retryUrl,
            data: retryOptions.data,
            queryParameters: retryOptions.queryParameters,
            options: Options(
              method: retryOptions.method,
              headers: {
                ...retryOptions.headers,
                'Authorization': 'Bearer $newAccessToken',
              },
              extra: {...retryOptions.extra, 'isRetry': true},
              contentType: retryOptions.contentType,
              responseType: retryOptions.responseType,
            ),
          );
          return handler.resolve(retryResponse);
        } on DioException catch (retryErr) {
          return handler.next(retryErr);
        } catch (_) {
          return handler.next(err);
        }
      }
    }
    handler.next(err);
  }
}
