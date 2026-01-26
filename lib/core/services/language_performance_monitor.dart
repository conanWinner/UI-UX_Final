import 'dart:async';
import 'package:flutter/foundation.dart';
import '../utils/logger.dart';

/// Performance monitoring service for language switching operations
class LanguagePerformanceMonitor {
  static final LanguagePerformanceMonitor _instance = LanguagePerformanceMonitor._internal();
  factory LanguagePerformanceMonitor() => _instance;
  LanguagePerformanceMonitor._internal();

  // Performance tracking
  final List<LanguageSwitchMetrics> _switchHistory = [];
  final Map<String, Stopwatch> _activeOperations = {};
  
  // Configuration
  static const int _maxHistorySize = 50;
  static const Duration _slowSwitchThreshold = Duration(milliseconds: 500);
  static const Duration _verySlowSwitchThreshold = Duration(seconds: 2);
  
  /// Start monitoring a language switch operation
  String startLanguageSwitch(String fromLanguage, String toLanguage) {
    final operationId = '${DateTime.now().millisecondsSinceEpoch}_${fromLanguage}_to_$toLanguage';
    final stopwatch = Stopwatch()..start();
    
    _activeOperations[operationId] = stopwatch;
    
    AppLogger.debug('Started monitoring language switch: $fromLanguage → $toLanguage (ID: $operationId)');
    return operationId;
  }
  
  /// Complete monitoring a language switch operation
  LanguageSwitchMetrics? completeLanguageSwitch(
    String operationId, 
    String fromLanguage, 
    String toLanguage, {
    bool success = true,
    String? errorMessage,
    Map<String, dynamic>? additionalData,
  }) {
    final stopwatch = _activeOperations.remove(operationId);
    if (stopwatch == null) {
      AppLogger.warning('No active operation found for ID: $operationId');
      return null;
    }
    
    stopwatch.stop();
    final duration = stopwatch.elapsed;
    
    final metrics = LanguageSwitchMetrics(
      operationId: operationId,
      fromLanguage: fromLanguage,
      toLanguage: toLanguage,
      duration: duration,
      success: success,
      errorMessage: errorMessage,
      timestamp: DateTime.now(),
      additionalData: additionalData ?? {},
    );
    
    _addToHistory(metrics);
    _logPerformanceResult(metrics);
    
    return metrics;
  }
  
  /// Add metrics to history with size management
  void _addToHistory(LanguageSwitchMetrics metrics) {
    _switchHistory.add(metrics);
    
    // Keep history size manageable
    if (_switchHistory.length > _maxHistorySize) {
      _switchHistory.removeAt(0);
    }
  }
  
  /// Log performance result with appropriate level
  void _logPerformanceResult(LanguageSwitchMetrics metrics) {
    final duration = metrics.duration;
    final durationMs = duration.inMilliseconds;
    
    if (!metrics.success) {
      AppLogger.error('Language switch failed: ${metrics.fromLanguage} → ${metrics.toLanguage} '
                     'after ${durationMs}ms. Error: ${metrics.errorMessage}');
    } else if (duration >= _verySlowSwitchThreshold) {
      AppLogger.warning('Very slow language switch: ${metrics.fromLanguage} → ${metrics.toLanguage} '
                       'took ${durationMs}ms (threshold: ${_verySlowSwitchThreshold.inMilliseconds}ms)');
    } else if (duration >= _slowSwitchThreshold) {
      AppLogger.warning('Slow language switch: ${metrics.fromLanguage} → ${metrics.toLanguage} '
                       'took ${durationMs}ms (threshold: ${_slowSwitchThreshold.inMilliseconds}ms)');
    } else {
      AppLogger.info('Language switch completed: ${metrics.fromLanguage} → ${metrics.toLanguage} '
                    'in ${durationMs}ms');
    }
  }
  
  /// Get performance statistics
  LanguagePerformanceStats getPerformanceStats() {
    if (_switchHistory.isEmpty) {
      return LanguagePerformanceStats.empty();
    }
    
    final successfulSwitches = _switchHistory.where((m) => m.success).toList();
    final failedSwitches = _switchHistory.where((m) => !m.success).toList();
    
    // Calculate timing statistics
    final durations = successfulSwitches.map((m) => m.duration).toList();
    Duration? averageDuration;
    Duration? minDuration;
    Duration? maxDuration;
    Duration? medianDuration;
    
    if (durations.isNotEmpty) {
      final totalMs = durations.fold<int>(0, (sum, d) => sum + d.inMicroseconds);
      averageDuration = Duration(microseconds: totalMs ~/ durations.length);
      
      durations.sort((a, b) => a.compareTo(b));
      minDuration = durations.first;
      maxDuration = durations.last;
      medianDuration = durations[durations.length ~/ 2];
    }
    
    // Count slow switches
    final slowSwitches = successfulSwitches.where((m) => m.duration >= _slowSwitchThreshold).length;
    final verySlowSwitches = successfulSwitches.where((m) => m.duration >= _verySlowSwitchThreshold).length;
    
    // Calculate success rate
    final successRate = _switchHistory.isNotEmpty 
        ? (successfulSwitches.length / _switchHistory.length) * 100 
        : 0.0;
    
    // Get language pair statistics
    final languagePairStats = <String, LanguagePairStats>{};
    for (final metrics in successfulSwitches) {
      final pairKey = '${metrics.fromLanguage}_to_${metrics.toLanguage}';
      final existing = languagePairStats[pairKey];
      
      if (existing == null) {
        languagePairStats[pairKey] = LanguagePairStats(
          fromLanguage: metrics.fromLanguage,
          toLanguage: metrics.toLanguage,
          switchCount: 1,
          totalDuration: metrics.duration,
          averageDuration: metrics.duration,
          minDuration: metrics.duration,
          maxDuration: metrics.duration,
        );
      } else {
        final newCount = existing.switchCount + 1;
        final newTotal = existing.totalDuration + metrics.duration;
        final newAverage = Duration(microseconds: newTotal.inMicroseconds ~/ newCount);
        
        languagePairStats[pairKey] = LanguagePairStats(
          fromLanguage: metrics.fromLanguage,
          toLanguage: metrics.toLanguage,
          switchCount: newCount,
          totalDuration: newTotal,
          averageDuration: newAverage,
          minDuration: metrics.duration < existing.minDuration ? metrics.duration : existing.minDuration,
          maxDuration: metrics.duration > existing.maxDuration ? metrics.duration : existing.maxDuration,
        );
      }
    }
    
    return LanguagePerformanceStats(
      totalSwitches: _switchHistory.length,
      successfulSwitches: successfulSwitches.length,
      failedSwitches: failedSwitches.length,
      successRate: successRate,
      averageDuration: averageDuration,
      minDuration: minDuration,
      maxDuration: maxDuration,
      medianDuration: medianDuration,
      slowSwitches: slowSwitches,
      verySlowSwitches: verySlowSwitches,
      languagePairStats: languagePairStats.values.toList(),
      recentFailures: failedSwitches.take(5).toList(),
    );
  }
  
  /// Get recent switch history
  List<LanguageSwitchMetrics> getRecentSwitches({int limit = 10}) {
    final recentSwitches = _switchHistory.reversed.take(limit).toList();
    return recentSwitches;
  }
  
  /// Check if performance is healthy
  PerformanceHealthStatus getHealthStatus() {
    final stats = getPerformanceStats();
    
    if (stats.totalSwitches == 0) {
      return PerformanceHealthStatus(
        level: PerformanceHealthLevel.unknown,
        issues: ['No language switch data available'],
        recommendations: ['Perform some language switches to gather performance data'],
        stats: stats,
      );
    }
    
    final issues = <String>[];
    final recommendations = <String>[];
    PerformanceHealthLevel level = PerformanceHealthLevel.excellent;
    
    // Check success rate
    if (stats.successRate < 95) {
      level = PerformanceHealthLevel.poor;
      issues.add('Low success rate: ${stats.successRate.toStringAsFixed(1)}%');
      recommendations.add('Investigate and fix language switching failures');
    } else if (stats.successRate < 98) {
      level = PerformanceHealthLevel.fair;
      issues.add('Moderate success rate: ${stats.successRate.toStringAsFixed(1)}%');
    }
    
    // Check average duration
    if (stats.averageDuration != null) {
      final avgMs = stats.averageDuration!.inMilliseconds;
      if (avgMs > _verySlowSwitchThreshold.inMilliseconds) {
        level = PerformanceHealthLevel.poor;
        issues.add('Very slow average switch time: ${avgMs}ms');
        recommendations.add('Optimize translation loading and caching');
      } else if (avgMs > _slowSwitchThreshold.inMilliseconds) {
        if (level == PerformanceHealthLevel.excellent) {
          level = PerformanceHealthLevel.good;
        }
        issues.add('Slow average switch time: ${avgMs}ms');
        recommendations.add('Consider optimizing translation loading');
      }
    }
    
    // Check for frequent slow switches
    final slowSwitchRate = stats.totalSwitches > 0 
        ? (stats.slowSwitches / stats.totalSwitches) * 100 
        : 0.0;
    
    if (slowSwitchRate > 20) {
      if (level == PerformanceHealthLevel.excellent) {
        level = PerformanceHealthLevel.good;
      }
      issues.add('High rate of slow switches: ${slowSwitchRate.toStringAsFixed(1)}%');
      recommendations.add('Review translation file sizes and caching strategy');
    }
    
    // Check for recent failures
    if (stats.recentFailures.isNotEmpty) {
      final recentFailureRate = stats.recentFailures.length / 
          (stats.recentFailures.length + stats.successfulSwitches).clamp(1, double.infinity);
      
      if (recentFailureRate > 0.1) { // More than 10% recent failures
        level = PerformanceHealthLevel.poor;
        issues.add('Recent failures detected');
        recommendations.add('Check error logs and fix immediate issues');
      }
    }
    
    return PerformanceHealthStatus(
      level: level,
      issues: issues,
      recommendations: recommendations,
      stats: stats,
    );
  }
  
  /// Clear performance history
  void clearHistory() {
    final historySize = _switchHistory.length;
    _switchHistory.clear();
    
    AppLogger.info('Cleared language performance history ($historySize entries)');
  }
  
  /// Cancel an active operation
  void cancelOperation(String operationId) {
    final stopwatch = _activeOperations.remove(operationId);
    if (stopwatch != null) {
      stopwatch.stop();
      AppLogger.debug('Cancelled language switch operation: $operationId');
    }
  }
  
  /// Get active operations count
  int get activeOperationsCount => _activeOperations.length;
  
  /// Check if an operation is active
  bool isOperationActive(String operationId) {
    return _activeOperations.containsKey(operationId);
  }
}

/// Metrics for a single language switch operation
class LanguageSwitchMetrics {
  final String operationId;
  final String fromLanguage;
  final String toLanguage;
  final Duration duration;
  final bool success;
  final String? errorMessage;
  final DateTime timestamp;
  final Map<String, dynamic> additionalData;
  
  const LanguageSwitchMetrics({
    required this.operationId,
    required this.fromLanguage,
    required this.toLanguage,
    required this.duration,
    required this.success,
    this.errorMessage,
    required this.timestamp,
    required this.additionalData,
  });
  
  bool get isSlow => duration >= Duration(milliseconds: 500);
  bool get isVerySlow => duration >= Duration(seconds: 2);
  
  @override
  String toString() {
    return 'LanguageSwitchMetrics($fromLanguage → $toLanguage, '
           '${duration.inMilliseconds}ms, success: $success)';
  }
}

/// Performance statistics for language switching
class LanguagePerformanceStats {
  final int totalSwitches;
  final int successfulSwitches;
  final int failedSwitches;
  final double successRate;
  final Duration? averageDuration;
  final Duration? minDuration;
  final Duration? maxDuration;
  final Duration? medianDuration;
  final int slowSwitches;
  final int verySlowSwitches;
  final List<LanguagePairStats> languagePairStats;
  final List<LanguageSwitchMetrics> recentFailures;
  
  const LanguagePerformanceStats({
    required this.totalSwitches,
    required this.successfulSwitches,
    required this.failedSwitches,
    required this.successRate,
    this.averageDuration,
    this.minDuration,
    this.maxDuration,
    this.medianDuration,
    required this.slowSwitches,
    required this.verySlowSwitches,
    required this.languagePairStats,
    required this.recentFailures,
  });
  
  factory LanguagePerformanceStats.empty() {
    return const LanguagePerformanceStats(
      totalSwitches: 0,
      successfulSwitches: 0,
      failedSwitches: 0,
      successRate: 0.0,
      slowSwitches: 0,
      verySlowSwitches: 0,
      languagePairStats: [],
      recentFailures: [],
    );
  }
  
  @override
  String toString() {
    return 'LanguagePerformanceStats(total: $totalSwitches, success: $successRate%, '
           'avg: ${averageDuration?.inMilliseconds}ms)';
  }
}

/// Statistics for a specific language pair
class LanguagePairStats {
  final String fromLanguage;
  final String toLanguage;
  final int switchCount;
  final Duration totalDuration;
  final Duration averageDuration;
  final Duration minDuration;
  final Duration maxDuration;
  
  const LanguagePairStats({
    required this.fromLanguage,
    required this.toLanguage,
    required this.switchCount,
    required this.totalDuration,
    required this.averageDuration,
    required this.minDuration,
    required this.maxDuration,
  });
  
  @override
  String toString() {
    return 'LanguagePairStats($fromLanguage → $toLanguage: $switchCount switches, '
           'avg: ${averageDuration.inMilliseconds}ms)';
  }
}

/// Performance health status levels
enum PerformanceHealthLevel {
  excellent,
  good,
  fair,
  poor,
  unknown,
}

/// Performance health status
class PerformanceHealthStatus {
  final PerformanceHealthLevel level;
  final List<String> issues;
  final List<String> recommendations;
  final LanguagePerformanceStats stats;
  
  const PerformanceHealthStatus({
    required this.level,
    required this.issues,
    required this.recommendations,
    required this.stats,
  });
  
  bool get isHealthy => level == PerformanceHealthLevel.excellent || level == PerformanceHealthLevel.good;
  
  @override
  String toString() {
    return 'PerformanceHealthStatus(level: $level, issues: ${issues.length}, '
           'recommendations: ${recommendations.length})';
  }
}