import 'dart:developer' as developer;

enum LogLevel {
  debug,
  info,
  warning,
  error,
}

class LoggerService {
  static const String _tag = 'MovieBase';
  
  static void debug(String message, {String? tag, dynamic error, StackTrace? stackTrace}) {
    _log(LogLevel.debug, message, tag: tag, error: error, stackTrace: stackTrace);
  }
  
  static void info(String message, {String? tag, dynamic error, StackTrace? stackTrace}) {
    _log(LogLevel.info, message, tag: tag, error: error, stackTrace: stackTrace);
  }
  
  static void warning(String message, {String? tag, dynamic error, StackTrace? stackTrace}) {
    _log(LogLevel.warning, message, tag: tag, error: error, stackTrace: stackTrace);
  }
  
  static void error(String message, {String? tag, dynamic error, StackTrace? stackTrace}) {
    _log(LogLevel.error, message, tag: tag, error: error, stackTrace: stackTrace);
  }
  
  static void _log(
    LogLevel level, 
    String message, {
    String? tag,
    dynamic error,
    StackTrace? stackTrace,
  }) {
    final logTag = tag ?? _tag;
    final timestamp = DateTime.now().toIso8601String();
    final levelStr = level.name.toUpperCase();
    
    String logMessage = '[$timestamp] [$levelStr] [$logTag] $message';
    
    if (error != null) {
      logMessage += '\nError: $error';
    }
    
    if (stackTrace != null) {
      logMessage += '\nStackTrace: $stackTrace';
    }
    
    // Use developer.log for better debugging in Flutter
    developer.log(
      logMessage,
      name: logTag,
      level: _getLevelValue(level),
      error: error,
      stackTrace: stackTrace,
    );
    
    // Also print to console for easy viewing
    print(logMessage);
  }
  
  static int _getLevelValue(LogLevel level) {
    switch (level) {
      case LogLevel.debug:
        return 500;
      case LogLevel.info:
        return 800;
      case LogLevel.warning:
        return 900;
      case LogLevel.error:
        return 1000;
    }
  }
  
  // Convenience methods for specific components
  static void apiCall(String endpoint, {Map<String, dynamic>? params}) {
    info('API Call: $endpoint', tag: 'API', error: params);
  }
  
  static void apiResponse(String endpoint, {int? statusCode, dynamic data}) {
    info('API Response: $endpoint (Status: $statusCode)', tag: 'API');
  }
  
  static void apiError(String endpoint, dynamic error, {StackTrace? stackTrace}) {
    LoggerService.error('API Error: $endpoint', tag: 'API', error: error, stackTrace: stackTrace);
  }
  
  static void dbOperation(String operation, {dynamic data}) {
    debug('DB Operation: $operation', tag: 'Database', error: data);
  }
  
  static void dbError(String operation, dynamic error, {StackTrace? stackTrace}) {
    LoggerService.error('DB Error: $operation', tag: 'Database', error: error, stackTrace: stackTrace);
  }
  
  static void navigation(String route, {Map<String, dynamic>? params}) {
    info('Navigation: $route', tag: 'Navigation', error: params);
  }
  
  static void bookmark(String action, int movieId, {dynamic error}) {
    if (error != null) {
      LoggerService.error('Bookmark Error: $action for movie $movieId', tag: 'Bookmark', error: error);
    } else {
      info('Bookmark: $action for movie $movieId', tag: 'Bookmark');
    }
  }
}