import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/link_scanner_error.dart';
import 'logging_service.dart';

/// Crash reporting service for link scanner
class CrashReportingService {
  static CrashReportingService? _instance;
  static CrashReportingService get instance => _instance ??= CrashReportingService._();
  
  CrashReportingService._();

  static const String _crashReportsKey = 'link_scanner_crash_reports';
  static const int _maxCrashReports = 50;
  static const Duration _reportRetentionPeriod = Duration(days: 30);

  SharedPreferences? _prefs;
  LoggingService? _loggingService;
  final List<CrashReport> _pendingReports = [];
  bool _isInitialized = false;
  bool _enableAutomaticReporting = false;
  bool _enableUserConsent = true;

  /// Initialize the crash reporting service
  Future<void> initialize({
    bool enableAutomaticReporting = false,
    bool enableUserConsent = true,
  }) async {
    if (_isInitialized) return;

    try {
      _prefs = await SharedPreferences.getInstance();
      _loggingService = LoggingService.instance;
      _enableAutomaticReporting = enableAutomaticReporting;
      _enableUserConsent = enableUserConsent;

      await _loadPendingReports();
      await _cleanupOldReports();

      _isInitialized = true;

      _loggingService?.logInfo('CrashReportingService initialized', {
        'automaticReporting': enableAutomaticReporting,
        'userConsent': enableUserConsent,
        'pendingReports': _pendingReports.length,
      });
    } catch (e) {
      debugPrint('Failed to initialize CrashReportingService: $e');
      _isInitialized = true; // Continue without crash reporting
    }
  }

  /// Reports a crash or critical error
  Future<void> reportCrash({
    required LinkScannerError error,
    StackTrace? stackTrace,
    Map<String, dynamic>? additionalContext,
  }) async {
    if (!_isInitialized) return;

    try {
      final crashReport = CrashReport(
        id: _generateReportId(),
        timestamp: DateTime.now(),
        error: error,
        stackTrace: stackTrace?.toString(),
        context: _gatherSystemContext(),
        additionalContext: additionalContext ?? {},
        appVersion: await _getAppVersion(),
        deviceInfo: await _getDeviceInfo(),
      );

      _pendingReports.add(crashReport);
      await _savePendingReports();

      _loggingService?.logCritical('Crash reported', {
        'reportId': crashReport.id,
        'errorType': error.runtimeType.toString(),
        'severity': error.severity.name,
      });

      // Attempt to send report if automatic reporting is enabled
      if (_enableAutomaticReporting && !_enableUserConsent) {
        await _sendReport(crashReport);
      }
    } catch (e) {
      _loggingService?.logError('Failed to report crash', {'error': e.toString()});
    }
  }

  /// Reports a non-fatal error
  Future<void> reportError({
    required LinkScannerError error,
    StackTrace? stackTrace,
    Map<String, dynamic>? additionalContext,
  }) async {
    if (!_isInitialized || !error.shouldReport) return;

    // Only report high severity and critical errors as crashes
    if (error.severity == ErrorSeverity.high || error.severity == ErrorSeverity.critical) {
      await reportCrash(
        error: error,
        stackTrace: stackTrace,
        additionalContext: additionalContext,
      );
    } else {
      // Log other errors for local analysis
      _loggingService?.logLinkScannerError(error, additionalContext);
    }
  }

  /// Gets pending crash reports
  List<CrashReport> getPendingReports() {
    return List.from(_pendingReports);
  }

  /// Gets crash report statistics
  CrashStatistics getCrashStatistics() {
    final now = DateTime.now();
    final last24Hours = now.subtract(const Duration(hours: 24));
    final last7Days = now.subtract(const Duration(days: 7));

    final recent24h = _pendingReports.where((report) => 
        report.timestamp.isAfter(last24Hours));
    final recent7d = _pendingReports.where((report) => 
        report.timestamp.isAfter(last7Days));

    // Group by error type
    final errorTypes = <String, int>{};
    for (final report in _pendingReports) {
      final errorType = report.error.runtimeType.toString();
      errorTypes[errorType] = (errorTypes[errorType] ?? 0) + 1;
    }

    return CrashStatistics(
      totalReports: _pendingReports.length,
      reportsLast24Hours: recent24h.length,
      reportsLast7Days: recent7d.length,
      errorTypeBreakdown: errorTypes,
      oldestReportTime: _pendingReports.isNotEmpty
          ? _pendingReports.map((r) => r.timestamp).reduce((a, b) => a.isBefore(b) ? a : b)
          : null,
      newestReportTime: _pendingReports.isNotEmpty
          ? _pendingReports.map((r) => r.timestamp).reduce((a, b) => a.isAfter(b) ? a : b)
          : null,
    );
  }

  /// Sends pending reports (with user consent if required)
  Future<bool> sendPendingReports({bool userConsented = false}) async {
    if (!_isInitialized) return false;

    if (_enableUserConsent && !userConsented) {
      _loggingService?.logWarning('Cannot send reports without user consent');
      return false;
    }

    bool allSent = true;
    final reportsToSend = List.from(_pendingReports);

    for (final report in reportsToSend) {
      try {
        final sent = await _sendReport(report);
        if (sent) {
          _pendingReports.remove(report);
        } else {
          allSent = false;
        }
      } catch (e) {
        _loggingService?.logError('Failed to send crash report', {
          'reportId': report.id,
          'error': e.toString(),
        });
        allSent = false;
      }
    }

    if (_pendingReports.length != reportsToSend.length) {
      await _savePendingReports();
    }

    _loggingService?.logInfo('Crash reports sent', {
      'totalReports': reportsToSend.length,
      'successfulSends': reportsToSend.length - _pendingReports.length,
      'allSent': allSent,
    });

    return allSent;
  }

  /// Clears all pending reports
  Future<void> clearPendingReports() async {
    _pendingReports.clear();
    await _savePendingReports();
    _loggingService?.logInfo('All pending crash reports cleared');
  }

  /// Exports crash reports as JSON
  String exportReportsAsJson() {
    final exportData = {
      'exportTime': DateTime.now().toIso8601String(),
      'totalReports': _pendingReports.length,
      'reports': _pendingReports.map((report) => report.toJson()).toList(),
    };

    return jsonEncode(exportData);
  }

  /// Sets automatic reporting preference
  void setAutomaticReporting(bool enabled) {
    _enableAutomaticReporting = enabled;
    _loggingService?.logInfo('Automatic crash reporting ${enabled ? 'enabled' : 'disabled'}');
  }

  /// Sets user consent requirement
  void setUserConsentRequired(bool required) {
    _enableUserConsent = required;
    _loggingService?.logInfo('User consent for crash reporting ${required ? 'required' : 'not required'}');
  }

  /// Generates a unique report ID
  String _generateReportId() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = DateTime.now().microsecond;
    return 'crash_${timestamp}_$random';
  }

  /// Gathers system context for crash reports
  Map<String, dynamic> _gatherSystemContext() {
    return {
      'platform': Platform.operatingSystem,
      'platformVersion': Platform.operatingSystemVersion,
      'isDebugMode': kDebugMode,
      'isProfileMode': kProfileMode,
      'isReleaseMode': kReleaseMode,
      'timestamp': DateTime.now().toIso8601String(),
      'timezone': DateTime.now().timeZoneName,
    };
  }

  /// Gets app version (placeholder - would integrate with package_info)
  Future<String> _getAppVersion() async {
    // This would integrate with package_info_plus to get actual version
    return '1.0.0+1';
  }

  /// Gets device information (placeholder - would integrate with device_info)
  Future<Map<String, dynamic>> _getDeviceInfo() async {
    // This would integrate with device_info_plus to get actual device info
    return {
      'platform': Platform.operatingSystem,
      'version': Platform.operatingSystemVersion,
      'locale': Platform.localeName,
    };
  }

  /// Sends a crash report to the reporting service
  Future<bool> _sendReport(CrashReport report) async {
    try {
      // This would implement actual crash report sending
      // For now, just simulate sending and log the attempt
      
      _loggingService?.logInfo('Sending crash report', {
        'reportId': report.id,
        'errorType': report.error.runtimeType.toString(),
        'timestamp': report.timestamp.toIso8601String(),
      });

      // Simulate network delay
      await Future.delayed(const Duration(milliseconds: 500));

      // In a real implementation, this would send to a crash reporting service
      // like Firebase Crashlytics, Sentry, or a custom endpoint
      
      return true; // Simulate successful send
    } catch (e) {
      _loggingService?.logError('Failed to send crash report', {
        'reportId': report.id,
        'error': e.toString(),
      });
      return false;
    }
  }

  /// Saves pending reports to storage
  Future<void> _savePendingReports() async {
    if (_prefs == null) return;

    try {
      final reportsData = {
        'version': '1.0.0',
        'lastUpdated': DateTime.now().toIso8601String(),
        'reports': _pendingReports.map((report) => report.toJson()).toList(),
      };

      final reportsJson = jsonEncode(reportsData);
      await _prefs!.setString(_crashReportsKey, reportsJson);
    } catch (e) {
      debugPrint('Error saving crash reports to storage: $e');
    }
  }

  /// Loads pending reports from storage
  Future<void> _loadPendingReports() async {
    if (_prefs == null) return;

    try {
      final reportsJson = _prefs!.getString(_crashReportsKey);
      if (reportsJson == null) return;

      final reportsData = jsonDecode(reportsJson) as Map<String, dynamic>;
      final reportsList = reportsData['reports'] as List<dynamic>? ?? [];

      _pendingReports.clear();

      for (final reportData in reportsList) {
        try {
          final report = CrashReport.fromJson(reportData as Map<String, dynamic>);
          _pendingReports.add(report);
        } catch (e) {
          debugPrint('Error loading crash report: $e');
        }
      }
    } catch (e) {
      debugPrint('Error loading crash reports from storage: $e');
      _pendingReports.clear();
    }
  }

  /// Cleans up old crash reports
  Future<void> _cleanupOldReports() async {
    final cutoffTime = DateTime.now().subtract(_reportRetentionPeriod);
    final initialCount = _pendingReports.length;

    _pendingReports.removeWhere((report) => report.timestamp.isBefore(cutoffTime));

    // Enforce maximum count
    if (_pendingReports.length > _maxCrashReports) {
      _pendingReports.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      _pendingReports.removeRange(_maxCrashReports, _pendingReports.length);
    }

    final removedCount = initialCount - _pendingReports.length;
    if (removedCount > 0) {
      _loggingService?.logInfo('Cleaned up old crash reports', {'removedCount': removedCount});
      await _savePendingReports();
    }
  }
}

/// Crash report data class
class CrashReport {
  final String id;
  final DateTime timestamp;
  final LinkScannerError error;
  final String? stackTrace;
  final Map<String, dynamic> context;
  final Map<String, dynamic> additionalContext;
  final String appVersion;
  final Map<String, dynamic> deviceInfo;

  const CrashReport({
    required this.id,
    required this.timestamp,
    required this.error,
    this.stackTrace,
    required this.context,
    required this.additionalContext,
    required this.appVersion,
    required this.deviceInfo,
  });

  /// Converts to JSON for storage/transmission
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'error': {
        'type': error.runtimeType.toString(),
        'severity': error.severity.name,
        'userMessage': error.userMessage,
        'technicalMessage': error.technicalMessage,
        'recoveryActions': error.recoveryActions.map((a) => a.name).toList(),
        'shouldReport': error.shouldReport,
      },
      'stackTrace': stackTrace,
      'context': context,
      'additionalContext': additionalContext,
      'appVersion': appVersion,
      'deviceInfo': deviceInfo,
    };
  }

  /// Creates from JSON
  factory CrashReport.fromJson(Map<String, dynamic> json) {
    // Note: This is a simplified version since we can't reconstruct the exact LinkScannerError
    // In a real implementation, you'd need to store enough information to recreate the error
    final errorData = json['error'] as Map<String, dynamic>;
    
    return CrashReport(
      id: json['id'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      error: UnknownError(message: errorData['technicalMessage'] as String? ?? 'Unknown error'),
      stackTrace: json['stackTrace'] as String?,
      context: json['context'] as Map<String, dynamic>? ?? {},
      additionalContext: json['additionalContext'] as Map<String, dynamic>? ?? {},
      appVersion: json['appVersion'] as String? ?? 'unknown',
      deviceInfo: json['deviceInfo'] as Map<String, dynamic>? ?? {},
    );
  }

  @override
  String toString() {
    return 'CrashReport(id: $id, timestamp: $timestamp, error: ${error.runtimeType})';
  }
}

/// Crash statistics
class CrashStatistics {
  final int totalReports;
  final int reportsLast24Hours;
  final int reportsLast7Days;
  final Map<String, int> errorTypeBreakdown;
  final DateTime? oldestReportTime;
  final DateTime? newestReportTime;

  const CrashStatistics({
    required this.totalReports,
    required this.reportsLast24Hours,
    required this.reportsLast7Days,
    required this.errorTypeBreakdown,
    this.oldestReportTime,
    this.newestReportTime,
  });

  /// Gets crash rate (crashes per hour in last 24 hours)
  double get crashRate {
    if (reportsLast24Hours == 0) return 0.0;
    return reportsLast24Hours / 24.0;
  }

  /// Gets the most common error type
  String? get mostCommonErrorType {
    if (errorTypeBreakdown.isEmpty) return null;
    
    return errorTypeBreakdown.entries
        .reduce((a, b) => a.value > b.value ? a : b)
        .key;
  }

  /// Converts to JSON
  Map<String, dynamic> toJson() {
    return {
      'totalReports': totalReports,
      'reportsLast24Hours': reportsLast24Hours,
      'reportsLast7Days': reportsLast7Days,
      'errorTypeBreakdown': errorTypeBreakdown,
      'crashRate': crashRate,
      'mostCommonErrorType': mostCommonErrorType,
      'oldestReportTime': oldestReportTime?.toIso8601String(),
      'newestReportTime': newestReportTime?.toIso8601String(),
    };
  }

  @override
  String toString() {
    return 'CrashStatistics(total: $totalReports, last24h: $reportsLast24Hours, '
           'crashRate: ${crashRate.toStringAsFixed(2)}/hour, '
           'mostCommon: $mostCommonErrorType)';
  }
}