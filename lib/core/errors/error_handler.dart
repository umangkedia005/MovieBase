import 'package:dio/dio.dart';
import 'app_error.dart';

class ErrorHandler {
  static AppError handleError(dynamic error) {
    if (error is DioException) {
      return _handleDioError(error);
    } else if (error is AppError) {
      return error;
    } else {
      return UnknownError(
        'An unexpected error occurred: ${error.toString()}',
        originalError: error,
      );
    }
  }

  static AppError _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return NetworkError(
          'Connection timeout. Please check your internet connection.',
          code: 'TIMEOUT',
          originalError: error,
        );

      case DioExceptionType.connectionError:
        return NetworkError(
          'No internet connection. Please check your network settings.',
          code: 'NO_CONNECTION',
          originalError: error,
        );

      case DioExceptionType.badResponse:
        return _handleHttpError(error);

      case DioExceptionType.cancel:
        return NetworkError(
          'Request was cancelled.',
          code: 'CANCELLED',
          originalError: error,
        );

      case DioExceptionType.unknown:
      default:
        return NetworkError(
          'Network error occurred. Please try again.',
          code: 'UNKNOWN_NETWORK',
          originalError: error,
        );
    }
  }

  static AppError _handleHttpError(DioException error) {
    final statusCode = error.response?.statusCode;
    final message = _getHttpErrorMessage(statusCode);

    return ApiError(
      message,
      statusCode: statusCode,
      code: 'HTTP_$statusCode',
      originalError: error,
    );
  }

  static String _getHttpErrorMessage(int? statusCode) {
    switch (statusCode) {
      case 400:
        return 'Bad request. Please check your input.';
      case 401:
        return 'Authentication failed. Please check your API key.';
      case 403:
        return 'Access forbidden. You don\'t have permission to access this resource.';
      case 404:
        return 'Resource not found.';
      case 429:
        return 'Too many requests. Please try again later.';
      case 500:
        return 'Internal server error. Please try again later.';
      case 502:
        return 'Bad gateway. Please try again later.';
      case 503:
        return 'Service unavailable. Please try again later.';
      case 504:
        return 'Gateway timeout. Please try again later.';
      default:
        return 'Server error occurred. Please try again later.';
    }
  }

  static String getUserFriendlyMessage(AppError error) {
    if (error is NetworkError) {
      switch (error.code) {
        case 'TIMEOUT':
          return 'Connection is taking too long. Please try again.';
        case 'NO_CONNECTION':
          return 'Please check your internet connection and try again.';
        case 'CANCELLED':
          return 'Request was cancelled.';
        default:
          return 'Network error. Please check your connection.';
      }
    } else if (error is ApiError) {
      switch (error.statusCode) {
        case 401:
          return 'Authentication error. Please restart the app.';
        case 404:
          return 'The requested content was not found.';
        case 429:
          return 'Too many requests. Please wait a moment and try again.';
        case 500:
        case 502:
        case 503:
        case 504:
          return 'Server is temporarily unavailable. Please try again later.';
        default:
          return 'Something went wrong. Please try again.';
      }
    } else if (error is CacheError) {
      return 'Unable to load cached data. Please check your connection.';
    } else {
      return 'An unexpected error occurred. Please try again.';
    }
  }
}