import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/link_scanner_error.dart';
import '../models/scanned_link.dart';
import 'logging_service.dart';
import 'crash_reporting_service.dart';
import 'performance_manager.dart';
import 'graceful_degradation_service.dart';

/// Comprehensive monitoring service for link scanner operations
class MonitoringService {
  static MonitoringService? _instance;
  static MonitoringService get instance => _instance ??= MonitoringService._();
  
  MonitoringService._();

  LoggingService? _loggingService;
  CrashReportingService? _crashReportingService;
  PerformanceManager? _performanceManager;
  GracefulDegradationService? _degradationService;
  
  Timer? _metricsCollectionTimer;
  Timer? _healthCheckTimer;
  
  bool _isInitialized = false;
  bool _enableMetricsCollection = true;
  bool _enableHealthChecks = true;
  
  // Monitoring configuration
  static const Duration _metricsCollectionInterval = Duration(minutes: 5);
  static const Duration _healthCheckInterval = Duration(minutes: 1);
  
  // Health thresholds
  static const double _maxErrorRate = 10.0; // 10% error rate threshold
  static const double _maxCrashRate = 1.0;  // 1 crash per hour threshold
  static const int _maxActiveOverlays = 100;
  static const double _maxRateLimitUtilization = 0.8; // 80% rate limit utilization

  /// Initialize the monitoring service
  Future<void> initialize({
    bool enableMetricsCollection = true,
    bool enableHealthChecks = true,
    bool enableCrashReporting = false,
    bool enableFileLogging = false,
  }) async {
    if (_isInitialized) return;

    try {
      // Initialize logging service
      _loggingService = LoggingService.instance;
      await _loggingService!.initialize(
        enableFileLogging: enableFileLogging,
        minimumLogLevel: kDebugMode ? LogLevel.debug : LogLevel.info,
      );

      // Initialize crash reporting service
      _crashReportingService = CrashReportingService.instance;
      await _crashReportingService!.initialize(
        enableAutomaticReporting: enableCrashReporting,
      );

      // Get references to other services
      _performanceManager = PerformanceManager.instance;
      _degradationService = GracefulDegradationService.instance;

      _enableMetricsCollection = enableMetricsCollection;
      _enableHealthChecks = enableHealthChecks;

      // Start monitoring timers
      if (_enableMetricsCollection) {
        _startMetricsCollection();
      }

      if (_enableHealthChecks) {
        _startHealthChecks();
      }

      _isInitialized = true;

      _loggingService!.logInfo('MonitoringService initialized', {
        'metricsCollection': enableMetricsCollection,
        'healthChecks': enableHealthChecks,
        'crashReporting': enableCrashReporting,
        'fileLogging': enableFileLogging,
      });
    } catch (e) {
      debugPrint('Failed to initialize MonitoringService: $e');
      _isInitialized = true; // Continue without full monitoring
    }
  }

  /// Records a scan operation for monitoring
  void recordScanOperation({
    required String url,
    required ScanResult result,
    Duration? totalDuration,
    Map<String, dynamic>? additionalContext,
  }) {
    if (!_isInitialized) return;

    try {
      // Log the scan operation
      _loggingService?.logScanOperation(
        url: url,
        result: result,
        duration: totalDuration,
        additionalContext: additionalContext,
      );

      // Report errors if they should be reported
      if (result.isError && result.errorMessage != null) {
        final error = ErrorUtils.fromException(Exception(result.errorMessage!));
        if (error.shouldReport) {
          _crashReportingService?.reportError(
            error: error,
            additionalContext: {
              'url': url,
              'scanTime': result.scanTime.inMilliseconds,
              ...?additionalContext,
            },
          );
        }
      }
    } catch (e) {
      debugPrint('Error recording scan operation: $e');
    }
  }

  /// Records a performance event
  void recordPerformanceEvent({
    required String event,
    required Duration duration,
    Map<String, dynamic>? context,
  }) {
    if (!_isInitialized) return;

    try {
      _loggingService?.logPerformanceEvent(
        event: event,
        duration: duration,
        context: context,
      );
    } catch (e) {
      debugPrint('Error recording performance event: $e');
    }
  }

  /// Records an error for monitoring and crash reporting
  void recordError({
    required LinkScannerError error,
    StackTrace? stackTrace,
    Map<String, dynamic>? additionalContext,
  }) {
    if (!_isInitialized) return;

    try {
      // Log the error
      _loggingService?.logLinkScannerError(error, additionalContext);

      // Report to crash reporting service if appropriate
      _crashReportingService?.reportError(
        error: error,
        stackTrace: stackTrace,
        additionalContext: additionalContext,
      );
    } catch (e) {
      debugPrint('Error recording error: $e');
    }
  }

  /// Gets comprehensive system health status
  SystemHealthStatus getSystemHealth() {
    if (!_isInitialized) {
      return SystemHealthStatus.unknown();
    }

    try {
      // Get performance metrics
      final performanceMetrics = _performanceManager?.getMetrics();
      
      // Get degradation status
      final degradationStatus = _degradationService?.getStatus();
      
      // Get log statistics
      final logStats = _loggingService?.getLogStatistics();
      
      // Get crash statistics
      final crashStats = _crashReportingService?.getCrashStatistics();

      // Calculate overall health score
      final healthScore = _calculateHealthScore(
        performanceMetrics: performanceMetrics,
        logStats: logStats,
        crashStats: crashStats,
        degradationStatus: degradationStatus,
      );

      // Determine health status
      HealthStatus status;
      if (healthScore >= 0.8) {
        status = HealthStatus.healthy;
      } else if (healthScore >= 0.6) {
        status = HealthStatus.warning;
      } else if (healthScore >= 0.4) {
        status = HealthStatus.degraded;
      } else {
        status = HealthStatus.critical;
      }

      return SystemHealthStatus(
        status: status,
        healthScore: healthScore,
        performanceMetrics: performanceMetrics,
        degradationStatus: degradationStatus,
        logStatistics: logStats,
        crashStatistics: crashStats,
        lastChecked: DateTime.now(),
        issues: _identifyHealthIssues(
          performanceMetrics: performanceMetrics,
          logStats: logStats,
          crashStats: crashStats,
          degradationStatus: degradationStatus,
        ),
      );
    } catch (e) {
      _loggingService?.logError('Error getting system health', {'error': e.toString()});
      return SystemHealthStatus.unknown();
    }
  }

  /// Gets monitoring statistics
  MonitoringStatistics getMonitoringStatistics() {
    return MonitoringStatistics(
      isInitialized: _isInitialized,
      metricsCollectionEnabled: _enableMetricsCollection,
      healthChecksEnabled: _enableHealthChecks,
      logStatistics: _loggingService?.getLogStatistics(),
      crashStatistics: _crashReportingService?.getCrashStatistics(),
      performanceMetrics: _performanceManager?.getMetrics(),
      lastHealthCheck: DateTime.now(),
    );
  }

  /// Exports comprehensive monitoring data
  Map<String, dynamic> exportMonitoringData() {
    final systemHealth = getSystemHealth();
    
    return {
      'exportTime': DateTime.now().toIso8601String(),
      'systemHealth': systemHealth.toJson(),
      'logs': _loggingService?.exportLogsAsJson(),
      'crashReports': _crashReportingService?.exportReportsAsJson(),
      'monitoringStats': getMonitoringStatistics().toJson(),
    };
  }

  /// Enables or disables metrics collection
  void setMetricsCollection(bool enabled) {
    _enableMetricsCollection = enabled;
    
    if (enabled && _metricsCollectionTimer == null) {
      _startMetricsCollection();
    } else if (!enabled && _metricsCollectionTimer != null) {
      _metricsCollectionTimer?.cancel();
      _metricsCollectionTimer = null;
    }
    
    _loggingService?.logInfo('Metrics collection ${enabled ? 'enabled' : 'disabled'}');
  }

  /// Enables or disables health checks
  void setHealthChecks(bool enabled) {
    _enableHealthChecks = enabled;
    
    if (enabled && _healthCheckTimer == null) {
      _startHealthChecks();
    } else if (!enabled && _healthCheckTimer != null) {
      _healthCheckTimer?.cancel();
      _healthCheckTimer = null;
    }
    
    _loggingService?.logInfo('Health checks ${enabled ? 'enabled' : 'disabled'}');
  }

  /// Starts periodic metrics collection
  void _startMetricsCollection() {
    _metricsCollectionTimer = Timer.periodic(_metricsCollectionInterval, (_) {
      _collectMetrics();
    });
  }

  /// Starts periodic health checks
  void _startHealthChecks() {
    _healthCheckTimer = Timer.periodic(_healthCheckInterval, (_) {
      _performHealthCheck();
    });
  }

  /// Collects and logs performance metrics
  void _collectMetrics() {
    try {
      final performanceMetrics = _performanceManager?.getMetrics();
      if (performanceMetrics != null) {
        _loggingService?.logPerformanceMetrics(performanceMetrics);
      }
    } catch (e) {
      _loggingService?.logError('Error collecting metrics', {'error': e.toString()});
    }
  }

  /// Performs health check and logs issues
  void _performHealthCheck() {
    try {
      final health = getSystemHealth();
      
      if (health.status != HealthStatus.healthy) {
        _loggingService?.logWarning('System health check failed', {
          'status': health.status.name,
          'healthScore': health.healthScore,
          'issues': health.issues,
        });
      }
      
      // Log critical issues
      for (final issue in health.issues) {
        if (issue.severity == IssueSeverity.critical) {
          _loggingService?.logCritical('Critical health issue detected', {
            'issue': issue.description,
            'severity': issue.severity.name,
          });
        }
      }
    } catch (e) {
      _loggingService?.logError('Error performing health check', {'error': e.toString()});
    }
  }

  /// Calculates overall system health score (0.0 to 1.0)
  double _calculateHealthScore({
    PerformanceMetrics? performanceMetrics,
    LogStatistics? logStats,
    CrashStatistics? crashStats,
    DegradationStatus? degradationStatus,
  }) {
    double score = 1.0;

    // Performance score (30% weight)
    if (performanceMetrics != null) {
      double perfScore = 1.0;
      
      // Penalize high timeout rate
      if (performanceMetrics.timeoutRate > 5.0) {
        perfScore -= 0.3;
      }
      
      // Penalize high rate limit hit rate
      if (performanceMetrics.rateLimitHitRate > 20.0) {
        perfScore -= 0.2;
      }
      
      // Penalize too many active overlays
      if (performanceMetrics.activeOverlays > _maxActiveOverlays) {
        perfScore -= 0.2;
      }
      
      score *= (perfScore * 0.3 + 0.7);
    }

    // Error rate score (25% weight)
    if (logStats != null) {
      double errorScore = 1.0;
      
      if (logStats.errorRate > _maxErrorRate) {
        errorScore = 1.0 - (logStats.errorRate / 100.0);
      }
      
      score *= (errorScore * 0.25 + 0.75);
    }

    // Crash rate score (25% weight)
    if (crashStats != null) {
      double crashScore = 1.0;
      
      if (crashStats.crashRate > _maxCrashRate) {
        crashScore = 1.0 - (crashStats.crashRate / 10.0);
      }
      
      score *= (crashScore * 0.25 + 0.75);
    }

    // Degradation score (20% weight)
    if (degradationStatus != null) {
      double degradationScore = 1.0;
      
      switch (degradationStatus.mode) {
        case DegradationMode.fullFunctionality:
          degradationScore = 1.0;
          break;
        case DegradationMode.notificationOnly:
        case DegradationMode.reducedFunctionality:
          degradationScore = 0.8;
          break;
        case DegradationMode.offlineOnly:
          degradationScore = 0.6;
          break;
        case DegradationMode.manualScanOnly:
          degradationScore = 0.4;
          break;
        case DegradationMode.disabled:
          degradationScore = 0.0;
          break;
      }
      
      score *= (degradationScore * 0.2 + 0.8);
    }

    return score.clamp(0.0, 1.0);
  }

  /// Identifies specific health issues
  List<HealthIssue> _identifyHealthIssues({
    PerformanceMetrics? performanceMetrics,
    LogStatistics? logStats,
    CrashStatistics? crashStats,
    DegradationStatus? degradationStatus,
  }) {
    final issues = <HealthIssue>[];

    // Performance issues
    if (performanceMetrics != null) {
      if (performanceMetrics.timeoutRate > 10.0) {
        issues.add(HealthIssue(
          type: IssueType.performance,
          severity: IssueSeverity.high,
          description: 'High scan timeout rate: ${performanceMetrics.timeoutRate.toStringAsFixed(1)}%',
        ));
      }
      
      if (performanceMetrics.activeOverlays > _maxActiveOverlays) {
        issues.add(HealthIssue(
          type: IssueType.memory,
          severity: IssueSeverity.medium,
          description: 'Too many active overlays: ${performanceMetrics.activeOverlays}',
        ));
      }
      
      if (performanceMetrics.rateLimitUtilization > _maxRateLimitUtilization) {
        issues.add(HealthIssue(
          type: IssueType.performance,
          severity: IssueSeverity.medium,
          description: 'High rate limit utilization: ${(performanceMetrics.rateLimitUtilization * 100).toStringAsFixed(1)}%',
        ));
      }
    }

    // Error rate issues
    if (logStats != null && logStats.errorRate > _maxErrorRate) {
      issues.add(HealthIssue(
        type: IssueType.error,
        severity: logStats.errorRate > 20.0 ? IssueSeverity.high : IssueSeverity.medium,
        description: 'High error rate: ${logStats.errorRate.toStringAsFixed(1)}%',
      ));
    }

    // Crash rate issues
    if (crashStats != null && crashStats.crashRate > _maxCrashRate) {
      issues.add(HealthIssue(
        type: IssueType.crash,
        severity: crashStats.crashRate > 5.0 ? IssueSeverity.critical : IssueSeverity.high,
        description: 'High crash rate: ${crashStats.crashRate.toStringAsFixed(2)} crashes/hour',
      ));
    }

    // Degradation issues
    if (degradationStatus != null) {
      switch (degradationStatus.mode) {
        case DegradationMode.disabled:
          issues.add(HealthIssue(
            type: IssueType.service,
            severity: IssueSeverity.critical,
            description: 'Link scanning is completely disabled',
          ));
          break;
        case DegradationMode.manualScanOnly:
          issues.add(HealthIssue(
            type: IssueType.permission,
            severity: IssueSeverity.high,
            description: 'Automatic scanning disabled due to missing permissions',
          ));
          break;
        case DegradationMode.offlineOnly:
          issues.add(HealthIssue(
            type: IssueType.network,
            severity: IssueSeverity.medium,
            description: 'Operating in offline mode only',
          ));
          break;
        default:
          break;
      }
    }

    return issues;
  }

  /// Disposes of the monitoring service
  void dispose() {
    _metricsCollectionTimer?.cancel();
    _healthCheckTimer?.cancel();
    _loggingService?.dispose();
  }
}

/// System health status
class SystemHealthStatus {
  final HealthStatus status;
  final double healthScore;
  final PerformanceMetrics? performanceMetrics;
  final DegradationStatus? degradationStatus;
  final LogStatistics? logStatistics;
  final CrashStatistics? crashStatistics;
  final DateTime lastChecked;
  final List<HealthIssue> issues;

  const SystemHealthStatus({
    required this.status,
    required this.healthScore,
    this.performanceMetrics,
    this.degradationStatus,
    this.logStatistics,
    this.crashStatistics,
    required this.lastChecked,
    required this.issues,
  });

  factory SystemHealthStatus.unknown() {
    return SystemHealthStatus(
      status: HealthStatus.unknown,
      healthScore: 0.0,
      lastChecked: DateTime.now(),
      issues: [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status.name,
      'healthScore': healthScore,
      'performanceMetrics': performanceMetrics?.toJson(),
      'degradationStatus': degradationStatus?.toJson(),
      'logStatistics': logStatistics?.toJson(),
      'crashStatistics': crashStatistics?.toJson(),
      'lastChecked': lastChecked.toIso8601String(),
      'issues': issues.map((issue) => issue.toJson()).toList(),
    };
  }
}

/// Health status levels
enum HealthStatus {
  healthy,
  warning,
  degraded,
  critical,
  unknown,
}

/// Health issue
class HealthIssue {
  final IssueType type;
  final IssueSeverity severity;
  final String description;

  const HealthIssue({
    required this.type,
    required this.severity,
    required this.description,
  });

  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'severity': severity.name,
      'description': description,
    };
  }
}

/// Issue types
enum IssueType {
  performance,
  memory,
  error,
  crash,
  service,
  permission,
  network,
}

/// Issue severity levels
enum IssueSeverity {
  low,
  medium,
  high,
  critical,
}

/// Monitoring statistics
class MonitoringStatistics {
  final bool isInitialized;
  final bool metricsCollectionEnabled;
  final bool healthChecksEnabled;
  final LogStatistics? logStatistics;
  final CrashStatistics? crashStatistics;
  final PerformanceMetrics? performanceMetrics;
  final DateTime lastHealthCheck;

  const MonitoringStatistics({
    required this.isInitialized,
    required this.metricsCollectionEnabled,
    required this.healthChecksEnabled,
    this.logStatistics,
    this.crashStatistics,
    this.performanceMetrics,
    required this.lastHealthCheck,
  });

  Map<String, dynamic> toJson() {
    return {
      'isInitialized': isInitialized,
      'metricsCollectionEnabled': metricsCollectionEnabled,
      'healthChecksEnabled': healthChecksEnabled,
      'logStatistics': logStatistics?.toJson(),
      'crashStatistics': crashStatistics?.toJson(),
      'performanceMetrics': performanceMetrics?.toJson(),
      'lastHealthCheck': lastHealthCheck.toIso8601String(),
    };
  }
}