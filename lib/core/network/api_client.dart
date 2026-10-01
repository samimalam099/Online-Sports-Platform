import 'package:dio/dio.dart';
import '../errors/app_exception.dart';
import 'dio_client.dart';

class ApiClient {
  final DioClient _dioClient;

  ApiClient(this._dioClient);

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dioClient.dio.get(
        path,
        queryParameters: queryParameters,
        options: options,
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw UnknownError(message: e.toString());
    }
  }

  Future<dynamic> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final opts = (options ?? Options()).copyWith(contentType: 'application/json');
      final response = await _dioClient.dio.post(
        path,
        data: data,
        queryParameters: queryParameters,
        options: opts,
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw UnknownError(message: e.toString());
    }
  }

  Future<dynamic> upload(
    String path, {
    required FormData formData,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dioClient.dio.post(
        path,
        data: formData,
        queryParameters: queryParameters,
        options: options,
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw UnknownError(message: e.toString());
    }
  }

  Future<dynamic> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final opts = (options ?? Options()).copyWith(contentType: 'application/json');
      final response = await _dioClient.dio.put(
        path,
        data: data,
        queryParameters: queryParameters,
        options: opts,
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw UnknownError(message: e.toString());
    }
  }

  Future<dynamic> patch(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final opts = (options ?? Options()).copyWith(contentType: 'application/json');
      final response = await _dioClient.dio.patch(
        path,
        data: data,
        queryParameters: queryParameters,
        options: opts,
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw UnknownError(message: e.toString());
    }
  }

  Future<dynamic> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dioClient.dio.delete(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
      return response.data;
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw UnknownError(message: e.toString());
    }
  }

  AppException _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return const NetworkError();

      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final data = error.response?.data;
        String? message;
        if (data is Map && data['message'] != null) {
          final rawMsg = data['message'];
          if (rawMsg is List) {
            message = rawMsg.map((e) => e.toString()).join('\n');
          } else {
            message = rawMsg.toString();
          }
        }

        switch (statusCode) {
          case 400:
            return ValidationError(
              message: message ?? 'Validation failed.',
              statusCode: 400,
              details: data,
            );
          case 401:
            return UnauthorizedError(
              message: message ?? 'Session expired. Please log in again.',
              statusCode: 401,
              details: data,
            );
          case 404:
            return NotFoundError(
              message: message ?? 'Requested item not found.',
              statusCode: 404,
              details: data,
            );
          case 500:
          case 502:
          case 503:
            return ServerError(
              message: message ?? 'Server encountered an error.',
              statusCode: statusCode,
              details: data,
            );
          default:
            return UnknownError(
              message: message ?? 'Request failed with status code $statusCode',
              statusCode: statusCode,
              details: data,
            );
        }

      case DioExceptionType.cancel:
        return const UnknownError(message: 'Request was cancelled.');

      default:
        return UnknownError(
            message: error.message ?? 'An unexpected network error occurred.');
    }
  }
}
