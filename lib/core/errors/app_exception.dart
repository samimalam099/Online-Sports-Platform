abstract class AppException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic details;

  const AppException({
    required this.message,
    this.statusCode,
    this.details,
  });

  @override
  String toString() => '$runtimeType: $message (statusCode: $statusCode)';
}

class NetworkError extends AppException {
  const NetworkError({
    super.message =
        'Backend server is offline or unreachable. Please check backend connection.',
    super.statusCode,
    super.details,
  });
}

class ServerError extends AppException {
  const ServerError({
    super.message = 'A server error occurred. Please try again later.',
    super.statusCode = 500,
    super.details,
  });
}

class UnauthorizedError extends AppException {
  const UnauthorizedError({
    super.message = 'Unauthorized request. Please log in again.',
    super.statusCode = 401,
    super.details,
  });
}

class ValidationError extends AppException {
  const ValidationError({
    super.message = 'Invalid request parameters.',
    super.statusCode = 400,
    super.details,
  });
}

class NotFoundError extends AppException {
  const NotFoundError({
    super.message = 'Requested resource not found.',
    super.statusCode = 404,
    super.details,
  });
}

class UnknownError extends AppException {
  const UnknownError({
    super.message = 'An unexpected error occurred.',
    super.statusCode,
    super.details,
  });
}
