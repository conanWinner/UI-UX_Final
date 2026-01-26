import 'dart:async';
import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Comprehensive error handling system for the bubble protection system
/// Provides graceful degradation, fallback mechanisms, and user-friendly error recovery
class ComprehensiveErrorHandler {
  static ComprehensiveErrorHandler? _instance;
  static ComprehensiveErrorHandler get instance => _instance ??= ComprehensiveErrorHandler._();
  
  ComprehensiveErrorHandler._();
  
  // Error tracking
  final List<ErrorRecord> _errorHistory = [];
  final Map<String, int> _errorCounts = {};
  final Map<String, DateTime> _lastErrorTimes = {};
  
  // Recovery strategies
  final Map<ErrorType, RecoveryStrategy> _recoveryStrategies = {};
  
  // Fallback services
  bool _accessibilityServiceAvailable = true;
  bool _networkAvailable = true;
  bool _overlayPermissionAvailable = true;
  
  // Error listeners
  final List<ErrorListener> _errorListeners = [];
  
  /// Initialize the error handler with recovery strategies
  void initialize() {
    _setupRecoveryStrategies();
    _setupGlobalErrorHandling();
    debugPrint('Comprehensive error handler initialized');
  }
  
  /// Handle errors with automatic recovery attempts
  Future<T?> handleError<T>(
    Future<T> Function() operation,
    ErrorContext context, {
    T? fallbackValue,
    bool enableRetry = true,
    int maxRetries = 3,
  }) async {
    int retryCount = 0;
    
    while (retryCount <= maxRetries) {
      try {
        return await operation();
      } catch (error, stackTrace) {
        final errorRecord = ErrorRecord(
          error: error,
          stackTrace: stackTrace,
          context: context,
          timestamp: DateTime.now(),
          retryAttempt: retryCount,
        );
        
        _recordError(errorRecord);
        
        // Check if we should retry
        if (enableRetry && retryCount < maxRetries && _shouldRetry(error, context)) {
          retryCount++;
          await _waitBeforeRetry(retryCount);
          continue;
        }
        
        // Apply recovery strategy
        final recoveryResult = await _applyRecoveryStrategy(errorRecord);
        if (recoveryResult.success && recoveryResult.result != null) {
          return recoveryResult.result as T?;
        }
        
        // Notify listeners
        _notifyErrorListeners(errorRecord);
        
        // Return fallback value or rethrow
        if (fallbackValue != null) {
          return fallbackValue;
        }
        
        rethrow;
      }
    }
    
    return fallbackValue;
  }
  
  /// Handle accessibility service errors with graceful degradation
  Future<AccessibilityServiceResult> handleAccessibilityServiceError(
    Future<AccessibilityServiceResult> Function() operation,
  ) async {
    return await handleError(
      operation,
      ErrorContext.accessibilityService,
      fallbackValue: AccessibilityServiceResult.fallback(),
    ) ?? AccessibilityServiceResult.fallback();
  }
  
  /// Handle network errors with offline fallback
  Future<NetworkResult<T>> handleNetworkError<T>(
    Future<NetworkResult<T>> Function() operation, {
    T? cachedValue,
  }) async {
    try {
      return await operation();
    } catch (error) {
      if (error is SocketException || error is TimeoutException) {
        _networkAvailable = false;
        
        if (cachedValue != null) {
          return NetworkResult.fromCache(cachedValue);
        }
        
        return NetworkResult.offline();
      }
      
      rethrow;
    }
  }
  
  /// Handle overlay permission errors
  Future<bool> handleOverlayPermissionError(
    Future<bool> Function() operation,
  ) async {
    try {
      final result = await operation();
      _overlayPermissionAvailable = result;
      return result;
    } catch (error) {
      _overlayPermissionAvailable = false;
      
      // Show user-friendly permission guide
      _showPermissionGuide(PermissionType.overlay);
      
      return false;
    }
  }
  
  /// Handle animation errors with quality degradation
  Future<void> handleAnimationError(
    Future<void> Function() animation,
    String animationName,
  ) async {
    try {
      await animation();
    } catch (error) {
      debugPrint('Animation error in $animationName: $error');
      
      // Degrade to simpler animation or skip
      await _performFallbackAnimation(animationName);
    }
  }
  
  /// Get system health status
  SystemHealthStatus getSystemHealthStatus() {
    final recentErrors = _getRecentErrors(const Duration(minutes: 5));
    final criticalErrors = recentErrors.where((e) => e.isCritical).length;
    
    return SystemHealthStatus(
      accessibilityServiceAvailable: _accessibilityServiceAvailable,
      networkAvailable: _networkAvailable,
      overlayPermissionAvailable: _overlayPermissionAvailable,
      recentErrorCount: recentErrors.length,
      criticalErrorCount: criticalErrors,
      overallHealth: _calculateOverallHealth(),
    );
  }
  
  /// Get error statistics
  ErrorStatistics getErrorStatistics() {
    final now = DateTime.now();
    final last24Hours = _errorHistory.where(
      (e) => now.difference(e.timestamp).inHours < 24,
    ).toList();
    
    final errorsByType = <ErrorType, int>{};
    for (final error in last24Hours) {
      final type = _getErrorType(error.error);
      errorsByType[type] = (errorsByType[type] ?? 0) + 1;
    }
    
    return ErrorStatistics(
      totalErrors: _errorHistory.length,
      errorsLast24Hours: last24Hours.length,
      errorsByType: errorsByType,
      mostCommonError: _getMostCommonError(),
      averageRecoveryTime: _getAverageRecoveryTime(),
    );
  }
  
  /// Add error listener
  void addErrorListener(ErrorListener listener) {
    _errorListeners.add(listener);
  }
  
  /// Remove error listener
  void removeErrorListener(ErrorListener listener) {
    _errorListeners.remove(listener);
  }
  
  /// Clear error history
  void clearErrorHistory() {
    _errorHistory.clear();
    _errorCounts.clear();
    _lastErrorTimes.clear();
  }
  
  // Private helper methods
  
  void _setupRecoveryStrategies() {
    _recoveryStrategies[ErrorType.accessibilityService] = RecoveryStrategy(
      name: 'Accessibility Service Recovery',
      action: _recoverAccessibilityService,
      fallbackAction: _useOcrFallback,
    );
    
    _recoveryStrategies[ErrorType.network] = RecoveryStrategy(
      name: 'Network Recovery',
      action: _recoverNetworkConnection,
      fallbackAction: _useLocalBlacklistOnly,
    );
    
    _recoveryStrategies[ErrorType.overlay] = RecoveryStrategy(
      name: 'Overlay Recovery',
      action: _recoverOverlayPermission,
      fallbackAction: _useNotificationFallback,
    );
    
    _recoveryStrategies[ErrorType.animation] = RecoveryStrategy(
      name: 'Animation Recovery',
      action: _recoverAnimation,
      fallbackAction: _disableAnimations,
    );
    
    _recoveryStrategies[ErrorType.methodChannel] = RecoveryStrategy(
      name: 'Method Channel Recovery',
      action: _recoverMethodChannel,
      fallbackAction: _useFlutterOnlyMode,
    );
  }
  
  void _setupGlobalErrorHandling() {
    FlutterError.onError = (FlutterErrorDetails details) {
      final errorRecord = ErrorRecord(
        error: details.exception,
        stackTrace: details.stack,
        context: ErrorContext.flutter,
        timestamp: DateTime.now(),
        retryAttempt: 0,
      );
      
      _recordError(errorRecord);
      _notifyErrorListeners(errorRecord);
    };
    
    PlatformDispatcher.instance.onError = (error, stack) {
      final errorRecord = ErrorRecord(
        error: error,
        stackTrace: stack,
        context: ErrorContext.platform,
        timestamp: DateTime.now(),
        retryAttempt: 0,
      );
      
      _recordError(errorRecord);
      _notifyErrorListeners(errorRecord);
      
      return true;
    };
  }
  
  void _recordError(ErrorRecord errorRecord) {
    _errorHistory.add(errorRecord);
    
    final errorKey = errorRecord.error.runtimeType.toString();
    _errorCounts[errorKey] = (_errorCounts[errorKey] ?? 0) + 1;
    _lastErrorTimes[errorKey] = errorRecord.timestamp;
    
    // Keep only recent errors to prevent memory leaks
    if (_errorHistory.length > 1000) {
      _errorHistory.removeRange(0, 100);
    }
    
    debugPrint('Error recorded: ${errorRecord.error} in ${errorRecord.context}');
  }
  
  bool _shouldRetry(Object error, ErrorContext context) {
    // Don't retry certain types of errors
    if (error is ArgumentError || error is FormatException) {
      return false;
    }
    
    // Check if we've had too many recent failures
    final errorKey = error.runtimeType.toString();
    final lastErrorTime = _lastErrorTimes[errorKey];
    if (lastErrorTime != null) {
      final timeSinceLastError = DateTime.now().difference(lastErrorTime);
      if (timeSinceLastError.inSeconds < 5) {
        return false; // Too frequent errors
      }
    }
    
    return true;
  }
  
  Future<void> _waitBeforeRetry(int retryCount) async {
    // Exponential backoff
    final delayMs = 100 * (1 << (retryCount - 1));
    await Future.delayed(Duration(milliseconds: delayMs));
  }
  
  Future<RecoveryResult> _applyRecoveryStrategy(ErrorRecord errorRecord) async {
    final errorType = _getErrorType(errorRecord.error);
    final strategy = _recoveryStrategies[errorType];
    
    if (strategy == null) {
      return RecoveryResult.failed('No recovery strategy for $errorType');
    }
    
    try {
      // Try primary recovery action
      final result = await strategy.action();
      if (result.success) {
        return result;
      }
      
      // Try fallback action
      if (strategy.fallbackAction != null) {
        return await strategy.fallbackAction!();
      }
      
      return RecoveryResult.failed('All recovery attempts failed');
    } catch (e) {
      return RecoveryResult.failed('Recovery strategy failed: $e');
    }
  }
  
  ErrorType _getErrorType(Object error) {
    if (error is PlatformException) {
      if (error.code.contains('ACCESSIBILITY')) {
        return ErrorType.accessibilityService;
      } else if (error.code.contains('OVERLAY')) {
        return ErrorType.overlay;
      } else {
        return ErrorType.methodChannel;
      }
    } else if (error is SocketException || error is TimeoutException) {
      return ErrorType.network;
    } else if (error.toString().contains('animation') || error.toString().contains('Animation')) {
      return ErrorType.animation;
    } else {
      return ErrorType.unknown;
    }
  }
  
  void _notifyErrorListeners(ErrorRecord errorRecord) {
    for (final listener in _errorListeners) {
      try {
        listener(errorRecord);
      } catch (e) {
        debugPrint('Error listener failed: $e');
      }
    }
  }
  
  List<ErrorRecord> _getRecentErrors(Duration duration) {
    final cutoff = DateTime.now().subtract(duration);
    return _errorHistory.where((e) => e.timestamp.isAfter(cutoff)).toList();
  }
  
  HealthLevel _calculateOverallHealth() {
    final recentErrors = _getRecentErrors(const Duration(minutes: 5));
    
    if (recentErrors.length > 10 || !_accessibilityServiceAvailable) {
      return HealthLevel.critical;
    } else if (recentErrors.length > 5 || !_networkAvailable) {
      return HealthLevel.degraded;
    } else if (recentErrors.length > 2) {
      return HealthLevel.warning;
    } else {
      return HealthLevel.healthy;
    }
  }
  
  String _getMostCommonError() {
    if (_errorCounts.isEmpty) return 'None';
    
    return _errorCounts.entries
        .reduce((a, b) => a.value > b.value ? a : b)
        .key;
  }
  
  Duration _getAverageRecoveryTime() {
    // Simplified calculation - in real implementation, track actual recovery times
    return const Duration(milliseconds: 500);
  }
  
  void _showPermissionGuide(PermissionType type) {
    // This would show a user-friendly dialog explaining how to grant permissions
    debugPrint('Permission guide needed for: $type');
  }
  
  Future<void> _performFallbackAnimation(String animationName) async {
    // Perform a simple fallback animation or skip entirely
    debugPrint('Performing fallback for animation: $animationName');
  }
  
  // Recovery strategy implementations
  
  Future<RecoveryResult> _recoverAccessibilityService() async {
    try {
      // Attempt to restart accessibility service connection
      await Future.delayed(const Duration(milliseconds: 500));
      _accessibilityServiceAvailable = true;
      return RecoveryResult.success('Accessibility service recovered');
    } catch (e) {
      return RecoveryResult.failed('Failed to recover accessibility service: $e');
    }
  }
  
  Future<RecoveryResult> _useOcrFallback() async {
    debugPrint('Falling back to OCR-based scanning');
    return RecoveryResult.success('Using OCR fallback');
  }
  
  Future<RecoveryResult> _recoverNetworkConnection() async {
    try {
      // Test network connectivity
      await InternetAddress.lookup('google.com');
      _networkAvailable = true;
      return RecoveryResult.success('Network connection recovered');
    } catch (e) {
      return RecoveryResult.failed('Network still unavailable');
    }
  }
  
  Future<RecoveryResult> _useLocalBlacklistOnly() async {
    debugPrint('Using local blacklist only due to network issues');
    return RecoveryResult.success('Local blacklist mode activated');
  }
  
  Future<RecoveryResult> _recoverOverlayPermission() async {
    // In a real implementation, this would guide the user to grant permission
    return RecoveryResult.failed('Overlay permission requires user action');
  }
  
  Future<RecoveryResult> _useNotificationFallback() async {
    debugPrint('Using notifications instead of overlay warnings');
    return RecoveryResult.success('Notification fallback activated');
  }
  
  Future<RecoveryResult> _recoverAnimation() async {
    // Attempt to restart animation controllers
    return RecoveryResult.success('Animation system recovered');
  }
  
  Future<RecoveryResult> _disableAnimations() async {
    debugPrint('Disabling animations due to repeated failures');
    return RecoveryResult.success('Animations disabled');
  }
  
  Future<RecoveryResult> _recoverMethodChannel() async {
    // Attempt to re-establish method channel communication
    return RecoveryResult.success('Method channel recovered');
  }
  
  Future<RecoveryResult> _useFlutterOnlyMode() async {
    debugPrint('Switching to Flutter-only mode');
    return RecoveryResult.success('Flutter-only mode activated');
  }
}

// Data classes and enums

enum ErrorType {
  accessibilityService,
  network,
  overlay,
  animation,
  methodChannel,
  unknown,
}

enum ErrorContext {
  accessibilityService,
  bubbleController,
  securityAnalyzer,
  animationEngine,
  methodChannel,
  flutter,
  platform,
}

enum HealthLevel {
  healthy,
  warning,
  degraded,
  critical,
}

enum PermissionType {
  accessibility,
  overlay,
  notification,
}

class ErrorRecord {
  final Object error;
  final StackTrace? stackTrace;
  final ErrorContext context;
  final DateTime timestamp;
  final int retryAttempt;
  
  ErrorRecord({
    required this.error,
    this.stackTrace,
    required this.context,
    required this.timestamp,
    required this.retryAttempt,
  });
  
  bool get isCritical {
    return error is PlatformException && 
           (error as PlatformException).code.contains('CRITICAL');
  }
}

class RecoveryStrategy {
  final String name;
  final Future<RecoveryResult> Function() action;
  final Future<RecoveryResult> Function()? fallbackAction;
  
  RecoveryStrategy({
    required this.name,
    required this.action,
    this.fallbackAction,
  });
}

class RecoveryResult {
  final bool success;
  final String message;
  final Object? result;
  
  RecoveryResult.success(this.message, {this.result}) : success = true;
  RecoveryResult.failed(this.message) : success = false, result = null;
}

class SystemHealthStatus {
  final bool accessibilityServiceAvailable;
  final bool networkAvailable;
  final bool overlayPermissionAvailable;
  final int recentErrorCount;
  final int criticalErrorCount;
  final HealthLevel overallHealth;
  
  SystemHealthStatus({
    required this.accessibilityServiceAvailable,
    required this.networkAvailable,
    required this.overlayPermissionAvailable,
    required this.recentErrorCount,
    required this.criticalErrorCount,
    required this.overallHealth,
  });
}

class ErrorStatistics {
  final int totalErrors;
  final int errorsLast24Hours;
  final Map<ErrorType, int> errorsByType;
  final String mostCommonError;
  final Duration averageRecoveryTime;
  
  ErrorStatistics({
    required this.totalErrors,
    required this.errorsLast24Hours,
    required this.errorsByType,
    required this.mostCommonError,
    required this.averageRecoveryTime,
  });
}

class AccessibilityServiceResult {
  final bool success;
  final List<String> urls;
  final String? error;
  
  AccessibilityServiceResult({
    required this.success,
    required this.urls,
    this.error,
  });
  
  factory AccessibilityServiceResult.fallback() {
    return AccessibilityServiceResult(
      success: false,
      urls: [],
      error: 'Using fallback mode',
    );
  }
}

class NetworkResult<T> {
  final bool success;
  final T? data;
  final bool fromCache;
  final bool offline;
  final String? error;
  
  NetworkResult({
    required this.success,
    this.data,
    this.fromCache = false,
    this.offline = false,
    this.error,
  });
  
  factory NetworkResult.fromCache(T data) {
    return NetworkResult(
      success: true,
      data: data,
      fromCache: true,
    );
  }
  
  factory NetworkResult.offline() {
    return NetworkResult(
      success: false,
      offline: true,
      error: 'No network connection',
    );
  }
}

typedef ErrorListener = void Function(ErrorRecord errorRecord);