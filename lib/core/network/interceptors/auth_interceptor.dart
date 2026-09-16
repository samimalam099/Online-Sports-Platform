import 'package:dio/dio.dart';
import '../../constants/app_constants.dart';
import '../../storage/secure_storage_service.dart';

class AuthInterceptor extends Interceptor {
  final SecureStorageService _secureStorage;

  AuthInterceptor(this._secureStorage);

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
    if (err.response?.statusCode == 401 && !err.requestOptions.extra.containsKey('isRetry')) {
      final refreshToken = await _secureStorage.read(AppConstants.refreshTokenKey);
      if (refreshToken != null && refreshToken.isNotEmpty) {
        try {
          final refreshDio = Dio(BaseOptions(
            baseUrl: err.requestOptions.baseUrl,
            headers: {'Content-Type': 'application/json'},
          ));

          final response = await refreshDio.post(
            '/auth/refresh',
            data: {'refreshToken': refreshToken},
          );

          if (response.statusCode == 200 && response.data != null) {
            final data = response.data['data'] ?? response.data;
            final newAccessToken = data['accessToken'] as String?;
            final newRefreshToken = data['refreshToken'] as String?;

            if (newAccessToken != null && newAccessToken.isNotEmpty) {
              await _secureStorage.write(AppConstants.authTokenKey, newAccessToken);
              if (newRefreshToken != null && newRefreshToken.isNotEmpty) {
                await _secureStorage.write(AppConstants.refreshTokenKey, newRefreshToken);
              }

              final retryOptions = err.requestOptions;
              retryOptions.headers['Authorization'] = 'Bearer $newAccessToken';
              retryOptions.extra['isRetry'] = true;

              final retryResponse = await refreshDio.fetch(retryOptions);
              return handler.resolve(retryResponse);
            }
          }
        } catch (_) {
          await _secureStorage.delete(AppConstants.authTokenKey);
          await _secureStorage.delete(AppConstants.refreshTokenKey);
        }
      } else {
        await _secureStorage.delete(AppConstants.authTokenKey);
        await _secureStorage.delete(AppConstants.refreshTokenKey);
      }
    }
    handler.next(err);
  }
}
