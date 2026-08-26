import 'app_exception.dart';

abstract class Failure {
  final String message;
  final int? statusCode;

  const Failure({
    required this.message,
    this.statusCode,
  });

  factory Failure.fromException(AppException exception) {
    return UIErrorFailure(
      message: exception.message,
      statusCode: exception.statusCode,
    );
  }
}

class UIErrorFailure extends Failure {
  const UIErrorFailure({
    required super.message,
    super.statusCode,
  });
}
