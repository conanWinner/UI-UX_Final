import 'dart:developer' as developer;

/// Application logger utility
class AppLogger {
  static const String _tag = 'ShieldNet';
  
  /// Log info message
  static void info(String message) {
    developer.log(message, name: _tag, level: 800);
  }
  
  /// Log error message
  static void error(String message) {
    developer.log(message, name: _tag, level: 1000);
  }
  
  /// Log warning message
  static void warning(String message) {
    developer.log(message, name: _tag, level: 900);
  }
  
  /// Log debug message
  static void debug(String message) {
    developer.log(message, name: _tag, level: 700);
  }
}