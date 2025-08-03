abstract class AppError implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;

  const AppError(
    this.message, {
    this.code,
    this.originalError,
  });

  @override
  String toString() => message;
}

class NetworkError extends AppError {
  const NetworkError(
    String message, {
    String? code,
    dynamic originalError,
  }) : super(message, code: code, originalError: originalError);
}

class ApiError extends AppError {
  final int? statusCode;

  const ApiError(
    String message, {
    this.statusCode,
    String? code,
    dynamic originalError,
  }) : super(message, code: code, originalError: originalError);
}

class CacheError extends AppError {
  const CacheError(
    String message, {
    String? code,
    dynamic originalError,
  }) : super(message, code: code, originalError: originalError);
}

class ValidationError extends AppError {
  const ValidationError(
    String message, {
    String? code,
    dynamic originalError,
  }) : super(message, code: code, originalError: originalError);
}

class UnknownError extends AppError {
  const UnknownError(
    String message, {
    String? code,
    dynamic originalError,
  }) : super(message, code: code, originalError: originalError);
}