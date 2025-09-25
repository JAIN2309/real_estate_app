import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';

class AppLogger {
  static const String _tag = 'RealEstateApp';
  
  // Log levels
  static const int _debug = 0;
  static const int _info = 1;
  static const int _warning = 2;
  static const int _error = 3;
  
  static void debug(String message, {String? tag, Object? error, StackTrace? stackTrace}) {
    _log(_debug, message, tag: tag, error: error, stackTrace: stackTrace);
  }
  
  static void info(String message, {String? tag, Object? error, StackTrace? stackTrace}) {
    _log(_info, message, tag: tag, error: error, stackTrace: stackTrace);
  }
  
  static void warning(String message, {String? tag, Object? error, StackTrace? stackTrace}) {
    _log(_warning, message, tag: tag, error: error, stackTrace: stackTrace);
  }
  
  static void error(String message, {String? tag, Object? error, StackTrace? stackTrace}) {
    _log(_error, message, tag: tag, error: error, stackTrace: stackTrace);
  }
  
  static void _log(
    int level, 
    String message, {
    String? tag, 
    Object? error, 
    StackTrace? stackTrace
  }) {
    if (kDebugMode) {
      final String logTag = tag ?? _tag;
      final String levelStr = _getLevelString(level);
      final String timestamp = DateTime.now().toIso8601String();
      
      String logMessage = '[$timestamp] [$levelStr] [$logTag] $message';
      
      if (error != null) {
        logMessage += '\nError: $error';
      }
      
      if (stackTrace != null) {
        logMessage += '\nStackTrace: $stackTrace';
      }
      
      // Use developer.log for better formatting in debug console
      developer.log(
        logMessage,
        name: logTag,
        level: _getDeveloperLogLevel(level),
        error: error,
        stackTrace: stackTrace,
      );
      
      // Also print to console for terminal visibility
      print(logMessage);
    }
  }
  
  static String _getLevelString(int level) {
    switch (level) {
      case _debug:
        return 'DEBUG';
      case _info:
        return 'INFO';
      case _warning:
        return 'WARNING';
      case _error:
        return 'ERROR';
      default:
        return 'UNKNOWN';
    }
  }
  
  static int _getDeveloperLogLevel(int level) {
    switch (level) {
      case _debug:
        return 500;
      case _info:
        return 800;
      case _warning:
        return 900;
      case _error:
        return 1000;
      default:
        return 800;
    }
  }
  
  // Specific logging methods for different components
  static void auth(String message, {Object? error, StackTrace? stackTrace}) {
    _log(_info, message, tag: 'AUTH', error: error, stackTrace: stackTrace);
  }
  
  static void authError(String message, {Object? error, StackTrace? stackTrace}) {
    _log(_error, message, tag: 'AUTH_ERROR', error: error, stackTrace: stackTrace);
  }
  
  static void firebase(String message, {Object? error, StackTrace? stackTrace}) {
    _log(_info, message, tag: 'FIREBASE', error: error, stackTrace: stackTrace);
  }
  
  static void firebaseError(String message, {Object? error, StackTrace? stackTrace}) {
    _log(_error, message, tag: 'FIREBASE_ERROR', error: error, stackTrace: stackTrace);
  }
  
  static void network(String message, {Object? error, StackTrace? stackTrace}) {
    _log(_info, message, tag: 'NETWORK', error: error, stackTrace: stackTrace);
  }
  
  static void networkError(String message, {Object? error, StackTrace? stackTrace}) {
    _log(_error, message, tag: 'NETWORK_ERROR', error: error, stackTrace: stackTrace);
  }
  
  static void ui(String message, {Object? error, StackTrace? stackTrace}) {
    _log(_info, message, tag: 'UI', error: error, stackTrace: stackTrace);
  }
  
  static void uiError(String message, {Object? error, StackTrace? stackTrace}) {
    _log(_error, message, tag: 'UI_ERROR', error: error, stackTrace: stackTrace);
  }
}
