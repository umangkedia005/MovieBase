import 'package:dio/dio.dart';
import '../../core/constants/api_constants.dart';

class ApiClient {
  static Dio createDio() {
    final dio = Dio(BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
    ));

    // Add interceptors
    dio.interceptors.add(_createAuthInterceptor());
    dio.interceptors.add(_createLoggingInterceptor());
    dio.interceptors.add(_createErrorInterceptor());

    return dio;
  }

  static InterceptorsWrapper _createAuthInterceptor() {
    return InterceptorsWrapper(
      onRequest: (options, handler) {
        // Add Bearer token to all requests
        options.headers['Authorization'] = 'Bearer ${ApiConstants.bearerToken}';
        options.headers['accept'] = 'application/json';
        handler.next(options);
      },
    );
  }

  static InterceptorsWrapper _createLoggingInterceptor() {
    return InterceptorsWrapper(
      onRequest: (options, handler) {
        print('🚀 REQUEST: ${options.method} ${options.uri}');
        print('📤 Headers: ${options.headers}');
        if (options.data != null) {
          print('📤 Data: ${options.data}');
        }
        handler.next(options);
      },
      onResponse: (response, handler) {
        print('✅ RESPONSE: ${response.statusCode} ${response.requestOptions.uri}');
        print('📥 Data: ${response.data}');
        handler.next(response);
      },
      onError: (error, handler) {
        print('❌ ERROR: ${error.requestOptions.method} ${error.requestOptions.uri}');
        print('❌ Message: ${error.message}');
        if (error.response != null) {
          print('❌ Status: ${error.response?.statusCode}');
          print('❌ Data: ${error.response?.data}');
        }
        handler.next(error);
      },
    );
  }

  static InterceptorsWrapper _createErrorInterceptor() {
    return InterceptorsWrapper(
      onError: (error, handler) {
        // Handle different types of errors
        if (error.type == DioExceptionType.connectionTimeout ||
            error.type == DioExceptionType.receiveTimeout ||
            error.type == DioExceptionType.sendTimeout) {
          error = error.copyWith(
            message: 'Connection timeout. Please check your internet connection.',
          );
        } else if (error.type == DioExceptionType.connectionError) {
          error = error.copyWith(
            message: 'No internet connection. Please check your network settings.',
          );
        } else if (error.response?.statusCode == 401) {
          error = error.copyWith(
            message: 'Authentication failed. Please check your API key.',
          );
        } else if (error.response?.statusCode == 404) {
          error = error.copyWith(
            message: 'Resource not found.',
          );
        } else if (error.response?.statusCode == 429) {
          error = error.copyWith(
            message: 'Too many requests. Please try again later.',
          );
        } else if (error.response?.statusCode != null && error.response!.statusCode! >= 500) {
          error = error.copyWith(
            message: 'Server error. Please try again later.',
          );
        }
        
        handler.next(error);
      },
    );
  }
}