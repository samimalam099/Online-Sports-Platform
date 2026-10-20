import 'package:dio/dio.dart';
import '../../../app/config/app_environment.dart';
import '../../../app/config/env_config.dart';
import '../../utils/logger.dart';

class FallbackHostInterceptor extends Interceptor {
  final Dio dio;
  bool _isSwitching = false;

  FallbackHostInterceptor(this.dio);

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    // Only attempt fallback in dev environment and on connection errors/timeouts
    if (EnvConfig.instance.environment != AppEnvironment.dev || _isSwitching) {
      return handler.next(err);
    }

    final isConnectionError = err.type == DioExceptionType.connectionError ||
        err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.receiveTimeout;

    if (!isConnectionError) {
      return handler.next(err);
    }

    _isSwitching = true;
    final currentBase = EnvConfig.instance.apiBaseUrl;
    final candidates = EnvConfig.devFallbackUrls
        .where((url) => url != currentBase)
        .toList();

    for (final candidate in candidates) {
      try {
        AppLogger.info('Testing fallback backend host: $candidate', tag: 'NETWORK');
        final probeDio = Dio(
          BaseOptions(
            baseUrl: candidate,
            connectTimeout: const Duration(milliseconds: 2500),
            receiveTimeout: const Duration(milliseconds: 2500),
          ),
        );
        final healthRes = await probeDio.get('/api/v1/health');
        if (healthRes.statusCode == 200) {
          AppLogger.info('Switched active backend host to: $candidate', tag: 'NETWORK');
          EnvConfig.setApiBaseUrl(candidate);
          dio.options.baseUrl = candidate;

          final reqOptions = err.requestOptions;
          final newPath = reqOptions.path.startsWith('http')
              ? reqOptions.path.replaceFirst(currentBase, candidate)
              : reqOptions.path;

          final response = await dio.request(
            newPath,
            data: reqOptions.data,
            queryParameters: reqOptions.queryParameters,
            options: Options(
              method: reqOptions.method,
              headers: reqOptions.headers,
              contentType: reqOptions.contentType,
              responseType: reqOptions.responseType,
            ),
          );
          _isSwitching = false;
          return handler.resolve(response);
        }
      } catch (_) {
        // Try next candidate
      }
    }

    _isSwitching = false;
    return handler.next(err);
  }
}
