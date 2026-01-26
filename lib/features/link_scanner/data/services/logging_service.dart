import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/link_scanner_error.dart';
import '../models/scanned_link.dart';
import 'performance_manager.dart';

/// Comprehensive logging service for link scanner operations
class LoggingService {
  static LoggingService? _instance;
  static LoggingService get instance => _instance ??= LoggingService._();
  
  LoggingService._();

  static const String _logsKey = 'link_scanner_logs';
  static const int _maxLogEntries = 1000;
  static const Duration _logRetentionPeriod = Duration(days: 7);

  SharedPreferences? _prefs;
  final List<LogEntry> _memoryLogs = [];
  bool _isInitialized = false;
  bool _enableFileLogging = false;
  LogLevel _minimumLogLevel = LogLevel.info;

  /// Initialize the logging service
  Future<void> initialize({
    bool enableFileLogging = false,
    LogLevel minimumLogLevel = LogLevel.info,
  }) async {
    if (_isInitialized) return;
    
    try {
      _prefs = await SharedPreferences.getInstance();
      _enableFileLogging = enableFileLogging;
      _minimumLogLevel = minimumLogLevel;
      
      await _loadLogsFromStorage();
      await _cleanupOldLogs();
      
      _isInitialized = true;
      
      // Log initialization
      logInfo('LoggingService initialized', {
        'fileLogging': enableFileLogging,
        'minimumLevel': minimumLogLevel.name,
        'existingLogs': _memoryLogs.length,
      });
    } catch (e) {
      debugPrint('Failed to initialize LoggingService: $e');
      _isInitialized = true; // Continue with memory-only logging
    }
  }

  /// Logs a debug message
  void logDebug(String message, [Map<String, dynamic>? context]) {
    _log(LogLevel.debug, message, context);
  }

  /// Logs an info message
  void logInfo(String message, [Map<String, dynamic>? context]) {
    _log(LogLevel.info, message, context);
  }

  /// Logs a warning message
  void logWarning(String message, [Map<String, dynamic>? context]) {
    _log(LogLevel.warning, message, context);
  }

  /// Logs an error message
  void logError(String message, [Map<String, dynamic>? context, Object? error, StackTrace? stackTrace]) {
    final errorContext = Map<String, dynamic>.from(context ?? {});
    
    if (error != null) {
      errorContext['error'] = error.toString();
      errorContext['errorType'] = error.runtimeType.toString();
    }
    
    if (stackTrace != null) {
      errorContext['stackTrace'] = stackTrace.toString();
    }
    
    _log(LogLevel.error, message, errorContext);
  }

  /// Logs a critical error
  void logCritical(String message, [Map<String, dynamic>? context, Object? error, StackTrace? stackTrace]) {
    final errorContext = Map<String, dynamic>.from(context ?? {});
    
    if (error != null) {
      errorContext['error'] = error.toString();
      errorContext['errorType'] = error.runtimeType.toString();
    }
    
    if (stackTrace != null) {
      errorContext['stackTrace'] = stackTrace.toString();
    }
    
    _log(LogLevel.critical, message, errorContext);
  }

  /// Logs a scan operation
  void logScanOperation({
    required String url,
    required ScanResult result,
    Duration? duration,
    Map<String, dynamic>? additionalContext,
  }) {
    final context = {
      'url': url,
      'status': result.status.name,
      'threats': result.threats.map((t) => t.name).toList(),
      'confidence': result.confidence,
      'scanTime': result.scanTime.inMilliseconds,
      'success': result.isSuccess,
      ...?additionalContext,
    };

    if (duration != null) {
      context['totalDuration'] = duration.inMilliseconds;
    }

    if (result.isError) {
      logWarning('Scan operation failed', context);
    } else {
      logInfo('Scan operation completed', context);
    }
  }

  /// Logs a performance event
  void logPerformanceEvent({
    required String event,
    required Duration duration,
    Map<String, dynamic>? context,
  }) {
    final perfContext = {
      'event': event,
      'duration': duration.inMilliseconds,
      'durationSeconds': duration.inSeconds,
      ...?context,
    };

    if (duration > const Duration(seconds: 2)) {
      logWarning('Slow performance detected', perfContext);
    } else {
      logDebug('Performance event', perfContext);
    }
  }

  /// Logs an error with LinkScannerError details
  void logLinkScannerError(LinkScannerError error, [Map<String, dynamic>? additionalContext]) {
    final context = {
      'errorType': error.runtimeType.toString(),
      'severity': error.severity.name,
      'userMessage': error.userMessage,
      'technicalMessage': error.technicalMessage,
      'recoveryActions': error.recoveryActions.map((a) => a.name).toList(),
      'shouldReport': error.shouldReport,
      ...?additionalContext,
    };

    switch (error.severity) {
      case ErrorSeverity.low:
        logInfo('Link scanner error (low severity)', context);
        break;
      case ErrorSeverity.medium:
        logWarning('Link scanner error (medium severity)', context);
        break;
      case ErrorSeverity.high:
        logError('Link scanner error (high severity)', context);
        break;
      case ErrorSeverity.critical:
        logCritical('Link scanner error (critical severity)', context);
        break;
    }
  }

  /// Logs performance metrics
  void logPerformanceMetrics(PerformanceMetrics metrics) {
    logInfo('Performance metrics', {
      'totalScansRequested': metrics.totalScansRequested,
      'scansRateLimited': metrics.scansRateLimited,
      'scansTimedOut': metrics.scansTimedOut,
      'overlaysCreated': metrics.overlaysCreated,
      'overlaysCleanedUp': metrics.overlaysCleanedUp,
      'activeOverlays': metrics.activeOverlays,
      'activeScanTimeouts': metrics.activeScanTimeouts,
      'rateLimitUtilization': metrics.rateLimitUtilization,
      'successRate': metrics.successRate,
      'timeoutRate': metrics.timeoutRate,
      'rateLimitHitRate': metrics.rateLimitHitRate,
    });
  }

  /// Gets recent logs
  List<LogEntry> getRecentLogs({
    int? limit,
    LogLevel? minimumLevel,
    DateTime? since,
  }) {
    var logs = List<LogEntry>.from(_memoryLogs);

    // Filter by minimum level
    if (minimumLevel != null) {
      logs = logs.where((log) => log.level.index >= minimumLevel.index).toList();
    }

    // Filter by time
    if (since != null) {
      logs = logs.where((log) => log.timestamp.isAfter(since)).toList();
    }

    // Sort by timestamp (newest first)
    logs.sort((a, b) => b.timestamp.compareTo(a.timestamp));

    // Apply limit
    if (limit != null && logs.length > limit) {
      logs = logs.take(limit).toList();
    }

    return logs;
  }

  /// Gets logs by category
  List<LogEntry> getLogsByCategory(String category, {int? limit}) {
    var logs = _memoryLogs
        .where((log) => log.category == category)
        .toList();

    logs.sort((a, b) => b.timestamp.compareTo(a.timestamp));

    if (limit != null && logs.length > limit) {
      logs = logs.take(limit).toList();
    }

    return logs;
  }

  /// Gets error logs only
  List<LogEntry> getErrorLogs({int? limit}) {
    return getRecentLogs(
      limit: limit,
      minimumLevel: LogLevel.error,
    );
  }

  /// Gets log statistics
  LogStatistics getLogStatistics() {
    final now = DateTime.now();
    final last24Hours = now.subtract(const Duration(hours: 24));
    final last7Days = now.subtract(const Duration(days: 7));

    final recent24h = _memoryLogs.where((log) => log.timestamp.isAfter(last24Hours));
    final recent7d = _memoryLogs.where((log) => log.timestamp.isAfter(last7Days));

    return LogStatistics(
      totalLogs: _memoryLogs.length,
      logsLast24Hours: recent24h.length,
      logsLast7Days: recent7d.length,
      errorCount: _memoryLogs.where((log) => log.level == LogLevel.error).length,
      warningCount: _memoryLogs.where((log) => log.level == LogLevel.warning).length,
      criticalCount: _memoryLogs.where((log) => log.level == LogLevel.critical).length,
      oldestLogTime: _memoryLogs.isNotEmpty 
          ? _memoryLogs.map((log) => log.timestamp).reduce((a, b) => a.isBefore(b) ? a : b)
          : null,
      newestLogTime: _memoryLogs.isNotEmpty
          ? _memoryLogs.map((log) => log.timestamp).reduce((a, b) => a.isAfter(b) ? a : b)
          : null,
    );
  }

  /// Exports logs as JSON string
  String exportLogsAsJson({
    DateTime? since,
    LogLevel? minimumLevel,
  }) {
    final logs = getRecentLogs(since: since, minimumLevel: minimumLevel);
    final exportData = {
      'exportTime': DateTime.now().toIso8601String(),
      'totalLogs': logs.length,
      'filters': {
        'since': since?.toIso8601String(),
        'minimumLevel': minimumLevel?.name,
      },
      'logs': logs.map((log) => log.toJson()).toList(),
    };

    return jsonEncode(exportData);
  }

  /// Clears all logs
  Future<void> clearLogs() async {
    _memoryLogs.clear();
    await _saveLogsToStorage();
    logInfo('All logs cleared');
  }

  /// Sets the minimum log level
  void setMinimumLogLevel(LogLevel level) {
    _minimumLogLevel = level;
    logInfo('Minimum log level changed', {'newLevel': level.name});
  }

  /// Enables or disables file logging
  void setFileLogging(bool enabled) {
    _enableFileLogging = enabled;
    logInfo('File logging ${enabled ? 'enabled' : 'disabled'}');
  }

  /// Internal logging method
  void _log(LogLevel level, String message, [Map<String, dynamic>? context]) {
    if (!_isInitialized || level.index < _minimumLogLevel.index) {
      return;
    }

    final logEntry = LogEntry(
      level: level,
      message: message,
      timestamp: DateTime.now(),
      category: _inferCategory(message, context),
      context: context ?? {},
    );

    // Add to memory logs
    _memoryLogs.add(logEntry);

    // Enforce memory limit
    if (_memoryLogs.length > _maxLogEntries) {
      _memoryLogs.removeAt(0);
    }

    // Console output in debug mode
    if (kDebugMode) {
      final contextStr = context?.isNotEmpty == true 
          ? ' | ${jsonEncode(context)}'
          : '';
      debugPrint('[${level.name.toUpperCase()}] $message$contextStr');
    }

    // Save to storage periodically
    _saveLogsToStorageAsync();

    // File logging if enabled
    if (_enableFileLogging) {
      _writeToFile(logEntry);
    }
  }

  /// Infers log category from message and context
  String _inferCategory(String message, Map<String, dynamic>? context) {
    final lowerMessage = message.toLowerCase();
    
    if (lowerMessage.contains('scan') || context?.containsKey('url') == true) {
      return 'scanning';
    } else if (lowerMessage.contains('performance') || context?.containsKey('duration') == true) {
      return 'performance';
    } else if (lowerMessage.contains('error') || lowerMessage.contains('failed')) {
      return 'error';
    } else if (lowerMessage.contains('permission') || lowerMessage.contains('service')) {
      return 'system';
    } else if (lowerMessage.contains('cache') || lowerMessage.contains('storage')) {
      return 'storage';
    } else {
      return 'general';
    }
  }

  /// Saves logs to storage asynchronously
  void _saveLogsToStorageAsync() {
    // Save every 10 log entries to avoid too frequent I/O
    if (_memoryLogs.length % 10 == 0) {
      _saveLogsToStorage();
    }
  }

  /// Saves logs to persistent storage
  Future<void> _saveLogsToStorage() async {
    if (_prefs == null) return;

    try {
      final logsData = {
        'version': '1.0.0',
        'lastUpdated': DateTime.now().toIso8601String(),
        'logs': _memoryLogs.map((log) => log.toJson()).toList(),
      };

      final logsJson = jsonEncode(logsData);
      await _prefs!.setString(_logsKey, logsJson);
    } catch (e) {
      debugPrint('Error saving logs to storage: $e');
    }
  }

  /// Loads logs from persistent storage
  Future<void> _loadLogsFromStorage() async {
    if (_prefs == null) return;

    try {
      final logsJson = _prefs!.getString(_logsKey);
      if (logsJson == null) return;

      final logsData = jsonDecode(logsJson) as Map<String, dynamic>;
      final logsList = logsData['logs'] as List<dynamic>? ?? [];

      _memoryLogs.clear();
      
      for (final logData in logsList) {
        try {
          final logEntry = LogEntry.fromJson(logData as Map<String, dynamic>);
          _memoryLogs.add(logEntry);
        } catch (e) {
          debugPrint('Error loading log entry: $e');
        }
      }
    } catch (e) {
      debugPrint('Error loading logs from storage: $e');
      _memoryLogs.clear();
    }
  }

  /// Cleans up old logs beyond retention period
  Future<void> _cleanupOldLogs() async {
    final cutoffTime = DateTime.now().subtract(_logRetentionPeriod);
    final initialCount = _memoryLogs.length;
    
    _memoryLogs.removeWhere((log) => log.timestamp.isBefore(cutoffTime));
    
    final removedCount = initialCount - _memoryLogs.length;
    if (removedCount > 0) {
      logInfo('Cleaned up old logs', {'removedCount': removedCount});
      await _saveLogsToStorage();
    }
  }

  /// Writes log entry to file (if file logging is enabled)
  Future<void> _writeToFile(LogEntry logEntry) async {
    // This would implement file writing logic
    // For now, just a placeholder since file I/O requires platform-specific implementation
    debugPrint('File logging: ${logEntry.toString()}');
  }

  /// Disposes of the logging service
  void dispose() {
    _saveLogsToStorage();
  }
}

/// Log entry data class
class LogEntry {
  final LogLevel level;
  final String message;
  final DateTime timestamp;
  final String category;
  final Map<String, dynamic> context;

  const LogEntry({
    required this.level,
    required this.message,
    required this.timestamp,
    required this.category,
    required this.context,
  });

  /// Converts to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'level': level.name,
      'message': message,
      'timestamp': timestamp.toIso8601String(),
      'category': category,
      'context': context,
    };
  }

  /// Creates from JSON
  factory LogEntry.fromJson(Map<String, dynamic> json) {
    return LogEntry(
      level: LogLevel.values.firstWhere(
        (l) => l.name == json['level'],
        orElse: () => LogLevel.info,
      ),
      message: json['message'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      category: json['category'] as String? ?? 'general',
      context: json['context'] as Map<String, dynamic>? ?? {},
    );
  }

  @override
  String toString() {
    final contextStr = context.isNotEmpty ? ' | ${jsonEncode(context)}' : '';
    return '[${timestamp.toIso8601String()}] [${level.name.toUpperCase()}] [$category] $message$contextStr';
  }
}

/// Log levels
enum LogLevel {
  debug,
  info,
  warning,
  error,
  critical,
}

/// Log statistics
class LogStatistics {
  final int totalLogs;
  final int logsLast24Hours;
  final int logsLast7Days;
  final int errorCount;
  final int warningCount;
  final int criticalCount;
  final DateTime? oldestLogTime;
  final DateTime? newestLogTime;

  const LogStatistics({
    required this.totalLogs,
    required this.logsLast24Hours,
    required this.logsLast7Days,
    required this.errorCount,
    required this.warningCount,
    required this.criticalCount,
    this.oldestLogTime,
    this.newestLogTime,
  });

  /// Gets error rate (percentage of logs that are errors or critical)
  double get errorRate {
    if (totalLogs == 0) return 0.0;
    return ((errorCount + criticalCount) / totalLogs) * 100;
  }

  /// Gets activity rate (logs per hour in last 24 hours)
  double get activityRate {
    if (logsLast24Hours == 0) return 0.0;
    return logsLast24Hours / 24.0;
  }

  /// Converts to JSON
  Map<String, dynamic> toJson() {
    return {
      'totalLogs': totalLogs,
      'logsLast24Hours': logsLast24Hours,
      'logsLast7Days': logsLast7Days,
      'errorCount': errorCount,
      'warningCount': warningCount,
      'criticalCount': criticalCount,
      'errorRate': errorRate,
      'activityRate': activityRate,
      'oldestLogTime': oldestLogTime?.toIso8601String(),
      'newestLogTime': newestLogTime?.toIso8601String(),
    };
  }

  @override
  String toString() {
    return 'LogStatistics(total: $totalLogs, errors: $errorCount, '
           'warnings: $warningCount, critical: $criticalCount, '
           'errorRate: ${errorRate.toStringAsFixed(1)}%)';
  }
}