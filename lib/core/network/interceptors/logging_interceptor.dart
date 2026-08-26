import 'package:dio/dio.dart';
import '../../utils/logger.dart';

class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    AppLogger.debug(
      'HTTP REQUEST [${options.method}] => ${options.uri}',
      tag: 'DIO',
    );
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    AppLogger.debug(
      'HTTP RESPONSE [${response.statusCode}] <= ${response.requestOptions.uri}',
      tag: 'DIO',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    AppLogger.error(
      'HTTP ERROR [${err.response?.statusCode ?? "NO_CODE"}] <= ${err.requestOptions.uri}',
      tag: 'DIO',
      error: err,
    );
    handler.next(err);
  }
}
