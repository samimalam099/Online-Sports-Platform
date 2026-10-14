import 'package:dio/dio.dart';
import '../../app/config/env_config.dart';
import '../storage/secure_storage_service.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/fallback_host_interceptor.dart';
import 'interceptors/logging_interceptor.dart';

class DioClient {
  final Dio _dio;

  DioClient(SecureStorageService secureStorageService)
      : _dio = Dio(
          BaseOptions(
            baseUrl: EnvConfig.instance.apiBaseUrl,
            connectTimeout:
                Duration(milliseconds: EnvConfig.instance.connectTimeoutMs),
            receiveTimeout:
                Duration(milliseconds: EnvConfig.instance.receiveTimeoutMs),
            headers: {
              'Accept': 'application/json',
            },
          ),
        ) {
    _dio.interceptors.addAll([
      FallbackHostInterceptor(_dio),
      AuthInterceptor(secureStorageService),
      LoggingInterceptor(),
    ]);
  }

  Dio get dio => _dio;
}
