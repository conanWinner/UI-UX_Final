import 'dart:async';
import 'package:flutter/foundation.dart';

/// Sealed class for Link Scanner specific errors
@immutable
sealed class LinkScannerError implements Exception {
  const LinkScannerError();

  /// Gets a user-friendly error message
  String get userMessage;

  /// Gets a technical error message for debugging
  String get technicalMessage;

  /// Gets the error severity level
  ErrorSeverity get severity;

  /// Gets suggested recovery actions
  List<RecoveryAction> get recoveryActions;

  /// Checks if this error should be reported to crash analytics
  bool get shouldReport;
}

/// Permission-related errors
final class AccessibilityPermissionDenied extends LinkScannerError {
  const AccessibilityPermissionDenied();

  @override
  String get userMessage => 'Accessibility permission is required for link scanning to work';

  @override
  String get technicalMessage => 'AccessibilityService permission not granted';

  @override
  ErrorSeverity get severity => ErrorSeverity.high;

  @override
  List<RecoveryAction> get recoveryActions => [
    RecoveryAction.requestPermission,
    RecoveryAction.openSettings,
    RecoveryAction.disableFeature,
  ];

  @override
  bool get shouldReport => false; // User action required, not a bug

  @override
  String toString() => 'AccessibilityPermissionDenied: $technicalMessage';
}

final class OverlayPermissionDenied extends LinkScannerError {
  const OverlayPermissionDenied();

  @override
  String get userMessage => 'Overlay permission is required to show safety warnings';

  @override
  String get technicalMessage => 'System overlay permission not granted';

  @override
  ErrorSeverity get severity => ErrorSeverity.medium;

  @override
  List<RecoveryAction> get recoveryActions => [
    RecoveryAction.requestPermission,
    RecoveryAction.useNotifications,
    RecoveryAction.openSettings,
  ];

  @override
  bool get shouldReport => false; // User action required, not a bug

  @override
  String toString() => 'OverlayPermissionDenied: $technicalMessage';
}

/// Service-related errors
final class ServiceNotRunning extends LinkScannerError {
  const ServiceNotRunning();

  @override
  String get userMessage => 'Link scanning service is not active';

  @override
  String get technicalMessage => 'LinkScannerAccessibilityService is not running';

  @override
  ErrorSeverity get severity => ErrorSeverity.high;

  @override
  List<RecoveryAction> get recoveryActions => [
    RecoveryAction.restartService,
    RecoveryAction.checkPermissions,
    RecoveryAction.openSettings,
  ];

  @override
  bool get shouldReport => true; // Could indicate a service crash

  @override
  String toString() => 'ServiceNotRunning: $technicalMessage';
}

final class ServiceCrashed extends LinkScannerError {
  final String? crashReason;
  final DateTime crashTime;

  const ServiceCrashed({
    this.crashReason,
    required this.crashTime,
  });

  @override
  String get userMessage => 'Link scanning service has stopped unexpectedly';

  @override
  String get technicalMessage => 
      'AccessibilityService crashed at $crashTime${crashReason != null ? ': $crashReason' : ''}';

  @override
  ErrorSeverity get severity => ErrorSeverity.critical;

  @override
  List<RecoveryAction> get recoveryActions => [
    RecoveryAction.restartService,
    RecoveryAction.restartApp,
    RecoveryAction.reportBug,
  ];

  @override
  bool get shouldReport => true; // Definitely a bug

  @override
  String toString() => 'ServiceCrashed: $technicalMessage';
}

/// Scan operation errors
final class ScanTimeout extends LinkScannerError {
  final String url;
  final Duration timeout;

  const ScanTimeout({
    required this.url,
    required this.timeout,
  });

  @override
  String get userMessage => 'Link scan is taking too long and was cancelled';

  @override
  String get technicalMessage => 
      'Scan timeout for $url after ${timeout.inSeconds}s';

  @override
  ErrorSeverity get severity => ErrorSeverity.low;

  @override
  List<RecoveryAction> get recoveryActions => [
    RecoveryAction.retryOperation,
    RecoveryAction.skipUrl,
  ];

  @override
  bool get shouldReport => false; // Network/performance issue, not a bug

  @override
  String toString() => 'ScanTimeout: $technicalMessage';
}

final class RateLimitExceeded extends LinkScannerError {
  final int currentRate;
  final int maxRate;

  const RateLimitExceeded({
    required this.currentRate,
    required this.maxRate,
  });

  @override
  String get userMessage => 'Too many links being scanned at once, please wait';

  @override
  String get technicalMessage => 
      'Rate limit exceeded: $currentRate/$maxRate scans per second';

  @override
  ErrorSeverity get severity => ErrorSeverity.low;

  @override
  List<RecoveryAction> get recoveryActions => [
    RecoveryAction.waitAndRetry,
    RecoveryAction.skipUrl,
  ];

  @override
  bool get shouldReport => false; // Expected behavior under load

  @override
  String toString() => 'RateLimitExceeded: $technicalMessage';
}

/// Network and data errors
final class NetworkError extends LinkScannerError {
  final String message;
  final int? statusCode;

  const NetworkError({
    required this.message,
    this.statusCode,
  });

  @override
  String get userMessage => 'Network connection problem while scanning links';

  @override
  String get technicalMessage => 
      'Network error${statusCode != null ? ' ($statusCode)' : ''}: $message';

  @override
  ErrorSeverity get severity => ErrorSeverity.medium;

  @override
  List<RecoveryAction> get recoveryActions => [
    RecoveryAction.retryOperation,
    RecoveryAction.useOfflineMode,
    RecoveryAction.checkConnection,
  ];

  @override
  bool get shouldReport => statusCode != null && statusCode! >= 500; // Server errors

  @override
  String toString() => 'NetworkError: $technicalMessage';
}

final class DatabaseError extends LinkScannerError {
  final String operation;
  final String message;

  const DatabaseError({
    required this.operation,
    required this.message,
  });

  @override
  String get userMessage => 'Problem accessing threat database';

  @override
  String get technicalMessage => 'Database error during $operation: $message';

  @override
  ErrorSeverity get severity => ErrorSeverity.medium;

  @override
  List<RecoveryAction> get recoveryActions => [
    RecoveryAction.retryOperation,
    RecoveryAction.useOfflineMode,
    RecoveryAction.clearCache,
  ];

  @override
  bool get shouldReport => true; // Could indicate data corruption

  @override
  String toString() => 'DatabaseError: $technicalMessage';
}

/// Configuration and initialization errors
final class InitializationError extends LinkScannerError {
  final String component;
  final String message;

  const InitializationError({
    required this.component,
    required this.message,
  });

  @override
  String get userMessage => 'Failed to start link scanning feature';

  @override
  String get technicalMessage => 'Initialization failed for $component: $message';

  @override
  ErrorSeverity get severity => ErrorSeverity.high;

  @override
  List<RecoveryAction> get recoveryActions => [
    RecoveryAction.restartApp,
    RecoveryAction.clearCache,
    RecoveryAction.reportBug,
  ];

  @override
  bool get shouldReport => true; // Initialization failures are bugs

  @override
  String toString() => 'InitializationError: $technicalMessage';
}

final class ConfigurationError extends LinkScannerError {
  final String setting;
  final String expectedValue;
  final String actualValue;

  const ConfigurationError({
    required this.setting,
    required this.expectedValue,
    required this.actualValue,
  });

  @override
  String get userMessage => 'Invalid configuration detected';

  @override
  String get technicalMessage => 
      'Invalid $setting: expected $expectedValue, got $actualValue';

  @override
  ErrorSeverity get severity => ErrorSeverity.medium;

  @override
  List<RecoveryAction> get recoveryActions => [
    RecoveryAction.resetSettings,
    RecoveryAction.useDefaults,
    RecoveryAction.openSettings,
  ];

  @override
  bool get shouldReport => false; // User configuration issue

  @override
  String toString() => 'ConfigurationError: $technicalMessage';
}

/// Unknown or unexpected errors
final class UnknownError extends LinkScannerError {
  final String message;
  final Object? originalError;
  final StackTrace? stackTrace;

  const UnknownError({
    required this.message,
    this.originalError,
    this.stackTrace,
  });

  @override
  String get userMessage => 'An unexpected error occurred';

  @override
  String get technicalMessage => 
      'Unknown error: $message${originalError != null ? ' (${originalError.runtimeType})' : ''}';

  @override
  ErrorSeverity get severity => ErrorSeverity.high;

  @override
  List<RecoveryAction> get recoveryActions => [
    RecoveryAction.retryOperation,
    RecoveryAction.restartApp,
    RecoveryAction.reportBug,
  ];

  @override
  bool get shouldReport => true; // Unknown errors should be investigated

  @override
  String toString() => 'UnknownError: $technicalMessage';
}

/// Error severity levels
enum ErrorSeverity {
  low,     // Minor issues, functionality still works
  medium,  // Some functionality affected
  high,    // Major functionality broken
  critical // Complete failure
}

/// Recovery action types
enum RecoveryAction {
  retryOperation,
  waitAndRetry,
  skipUrl,
  restartService,
  restartApp,
  requestPermission,
  openSettings,
  checkPermissions,
  checkConnection,
  useOfflineMode,
  useNotifications,
  disableFeature,
  clearCache,
  resetSettings,
  useDefaults,
  reportBug,
}

/// Extension to get user-friendly recovery action descriptions
extension RecoveryActionExtension on RecoveryAction {
  String get description {
    switch (this) {
      case RecoveryAction.retryOperation:
        return 'Try again';
      case RecoveryAction.waitAndRetry:
        return 'Wait a moment and try again';
      case RecoveryAction.skipUrl:
        return 'Skip this link';
      case RecoveryAction.restartService:
        return 'Restart scanning service';
      case RecoveryAction.restartApp:
        return 'Restart the app';
      case RecoveryAction.requestPermission:
        return 'Grant permission';
      case RecoveryAction.openSettings:
        return 'Open settings';
      case RecoveryAction.checkPermissions:
        return 'Check permissions';
      case RecoveryAction.checkConnection:
        return 'Check internet connection';
      case RecoveryAction.useOfflineMode:
        return 'Use offline scanning';
      case RecoveryAction.useNotifications:
        return 'Use notifications instead';
      case RecoveryAction.disableFeature:
        return 'Disable link scanning';
      case RecoveryAction.clearCache:
        return 'Clear cache';
      case RecoveryAction.resetSettings:
        return 'Reset to defaults';
      case RecoveryAction.useDefaults:
        return 'Use default settings';
      case RecoveryAction.reportBug:
        return 'Report this issue';
    }
  }

  bool get isUserAction {
    switch (this) {
      case RecoveryAction.requestPermission:
      case RecoveryAction.openSettings:
      case RecoveryAction.checkPermissions:
      case RecoveryAction.checkConnection:
      case RecoveryAction.reportBug:
        return true;
      default:
        return false;
    }
  }

  bool get isAutomaticAction {
    switch (this) {
      case RecoveryAction.retryOperation:
      case RecoveryAction.waitAndRetry:
      case RecoveryAction.skipUrl:
      case RecoveryAction.restartService:
      case RecoveryAction.useOfflineMode:
      case RecoveryAction.useNotifications:
      case RecoveryAction.clearCache:
      case RecoveryAction.resetSettings:
      case RecoveryAction.useDefaults:
        return true;
      default:
        return false;
    }
  }
}

/// Error recovery strategy manager
class ErrorRecoveryManager {
  static ErrorRecoveryManager? _instance;
  static ErrorRecoveryManager get instance => _instance ??= ErrorRecoveryManager._();
  
  ErrorRecoveryManager._();

  final Map<Type, int> _errorCounts = {};
  final Map<Type, DateTime> _lastErrorTimes = {};

  /// Records an error occurrence for tracking
  void recordError(LinkScannerError error) {
    final errorType = error.runtimeType;
    _errorCounts[errorType] = (_errorCounts[errorType] ?? 0) + 1;
    _lastErrorTimes[errorType] = DateTime.now();
  }

  /// Gets the number of times a specific error type has occurred
  int getErrorCount(Type errorType) {
    return _errorCounts[errorType] ?? 0;
  }

  /// Gets the last time a specific error type occurred
  DateTime? getLastErrorTime(Type errorType) {
    return _lastErrorTimes[errorType];
  }

  /// Determines if an error should trigger automatic recovery
  bool shouldAttemptRecovery(LinkScannerError error) {
    final errorType = error.runtimeType;
    final count = getErrorCount(errorType);
    final lastTime = getLastErrorTime(errorType);

    // Don't attempt recovery if we've had too many recent failures
    if (count > 3 && lastTime != null) {
      final timeSinceLastError = DateTime.now().difference(lastTime);
      if (timeSinceLastError < const Duration(minutes: 5)) {
        return false; // Too many recent failures
      }
    }

    // Only attempt recovery for certain error types
    return error.recoveryActions.any((action) => action.isAutomaticAction);
  }

  /// Gets the recommended recovery action for an error
  RecoveryAction? getRecommendedRecovery(LinkScannerError error) {
    final automaticActions = error.recoveryActions
        .where((action) => action.isAutomaticAction)
        .toList();

    if (automaticActions.isEmpty) return null;

    // For repeated errors, try different recovery strategies
    final errorCount = getErrorCount(error.runtimeType);
    final actionIndex = (errorCount - 1) % automaticActions.length;
    
    return automaticActions[actionIndex];
  }

  /// Resets error counts (useful for testing or after successful operations)
  void resetErrorCounts() {
    _errorCounts.clear();
    _lastErrorTimes.clear();
  }

  /// Gets error statistics for monitoring
  Map<String, dynamic> getErrorStatistics() {
    final stats = <String, dynamic>{};
    
    for (final entry in _errorCounts.entries) {
      final errorName = entry.key.toString().split('.').last;
      stats[errorName] = {
        'count': entry.value,
        'lastOccurrence': _lastErrorTimes[entry.key]?.toIso8601String(),
      };
    }
    
    return stats;
  }
}

/// Utility functions for error handling
class ErrorUtils {
  /// Converts any exception to a LinkScannerError
  static LinkScannerError fromException(Object exception, [StackTrace? stackTrace]) {
    if (exception is LinkScannerError) {
      return exception;
    }

    // Map common Flutter/Dart exceptions to specific LinkScannerError types
    if (exception is TimeoutException) {
      return ScanTimeout(
        url: 'unknown',
        timeout: exception.duration ?? const Duration(seconds: 3),
      );
    }

    if (exception.toString().contains('permission')) {
      if (exception.toString().toLowerCase().contains('accessibility')) {
        return const AccessibilityPermissionDenied();
      }
      if (exception.toString().toLowerCase().contains('overlay')) {
        return const OverlayPermissionDenied();
      }
    }

    if (exception.toString().toLowerCase().contains('network') ||
        exception.toString().toLowerCase().contains('connection')) {
      return NetworkError(message: exception.toString());
    }

    // Default to unknown error
    return UnknownError(
      message: exception.toString(),
      originalError: exception,
      stackTrace: stackTrace,
    );
  }

  /// Checks if an error indicates a permission issue
  static bool isPermissionError(LinkScannerError error) {
    return error is AccessibilityPermissionDenied || 
           error is OverlayPermissionDenied;
  }

  /// Checks if an error indicates a service issue
  static bool isServiceError(LinkScannerError error) {
    return error is ServiceNotRunning || 
           error is ServiceCrashed;
  }

  /// Checks if an error is recoverable
  static bool isRecoverable(LinkScannerError error) {
    return error.recoveryActions.isNotEmpty;
  }

  /// Gets a user-friendly error message with recovery suggestions
  static String getFullErrorMessage(LinkScannerError error) {
    final buffer = StringBuffer(error.userMessage);
    
    final userActions = error.recoveryActions
        .where((action) => action.isUserAction)
        .toList();
    
    if (userActions.isNotEmpty) {
      buffer.write('\n\nSuggested actions:');
      for (final action in userActions) {
        buffer.write('\n• ${action.description}');
      }
    }
    
    return buffer.toString();
  }
}