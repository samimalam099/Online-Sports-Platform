import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import '../errors/app_exception.dart';
import 'dio_client.dart';

/// Builds a multipart FormData payload for image uploads on both Web and native platforms.
/// Uses in-memory bytes on Web (where dart:io / MultipartFile.fromFile are unavailable)
/// and detects image extension/MIME from magic bytes so backend multer filters pass.
Future<FormData> buildImageUploadFormData(String filePath) async {
  if (!kIsWeb) {
    final fileName = filePath.split(RegExp(r'[\\/]')).last;
    return FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath, filename: fileName),
    });
  }

  final xFile = XFile(filePath);
  final bytes = await xFile.readAsBytes();
  String ext = 'jpg';
  String mimeSubtype = 'jpeg';

  if (bytes.length >= 8 &&
      bytes[0] == 0x89 &&
      bytes[1] == 0x50 &&
      bytes[2] == 0x4E &&
      bytes[3] == 0x47) {
    ext = 'png';
    mimeSubtype = 'png';
  } else if (bytes.length >= 12 &&
      bytes[0] == 0x52 &&
      bytes[1] == 0x49 &&
      bytes[2] == 0x46 &&
      bytes[3] == 0x46 &&
      bytes[8] == 0x57 &&
      bytes[9] == 0x45 &&
      bytes[10] == 0x42 &&
      bytes[11] == 0x50) {
    ext = 'webp';
    mimeSubtype = 'webp';
  }

  return FormData.fromMap({
    'file': MultipartFile.fromBytes(
      bytes,
      filename: 'upload_${DateTime.now().millisecondsSinceEpoch}.$ext',
      contentType: DioMediaType('image', mimeSubtype),
    ),
  });
}

class ApiClient {
  final DioClient _dioClient;

  ApiClient(this._dioClient);

  String _normalizePath(String path) {
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }
    final base = _dioClient.dio.options.baseUrl;
    final baseHasApiV1 = base.contains('/api/v1');
    final pathHasApiV1 = path.startsWith('/api/v1') || path.startsWith('api/v1');

    if (baseHasApiV1 && pathHasApiV1) {
      // Strip /api/v1 from path so baseUrl's /api/v1 is never duplicated
      final clean = path.replaceFirst(RegExp(r'^/?api/v1'), '');
      return clean.startsWith('/') ? clean : '/$clean';
    } else if (!baseHasApiV1 && !pathHasApiV1) {
      // Prepend /api/v1 if neither baseUrl nor path has it
      return path.startsWith('/') ? '/api/v1$path' : '/api/v1/$path';
    }
    return path.startsWith('/') ? path : '/$path';
  }

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dioClient.dio.get(
        _normalizePath(path),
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
        _normalizePath(path),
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
        _normalizePath(path),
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
        _normalizePath(path),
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
        _normalizePath(path),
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
        _normalizePath(path),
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
