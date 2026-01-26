import 'dart:async';
import 'dart:collection';
import 'package:flutter/foundation.dart';

/// Performance manager for link scanner operations
class PerformanceManager {
  static PerformanceManager? _instance;
  static PerformanceManager get instance => _instance ??= PerformanceManager._();
  
  PerformanceManager._();

  // Rate limiting configuration
  static const int _maxUrlsPerSecond = 10;
  static const Duration _rateLimitWindow = Duration(seconds: 1);
  
  // Scan timeout configuration
  static const Duration _maxScanTimeout = Duration(seconds: 3);
  
  // Memory management configuration
  static const int _maxActiveOverlays = 50;
  static const Duration _overlayCleanupInterval = Duration(minutes: 5);
  
  // Rate limiting state
  final Queue<DateTime> _scanTimestamps = Queue<DateTime>();
  
  // Active scan tracking
  final Map<String, Timer> _activeScanTimeouts = {};
  final Map<String, Completer<void>> _activeScanCompleters = {};
  
  // Overlay memory management
  final Map<String, OverlayInfo> _activeOverlays = {};
  Timer? _overlayCleanupTimer;
  
  // Performance metrics
  int _totalScansRequested = 0;
  int _scansRateLimited = 0;
  int _scansTimedOut = 0;
  int _overlaysCreated = 0;
  int _overlaysCleanedUp = 0;

  /// Initialize the performance manager
  void initialize() {
    _startOverlayCleanupTimer();
  }

  /// Checks if a new scan request can be processed (rate limiting)
  bool canProcessScan() {
    _totalScansRequested++;
    
    final now = DateTime.now();
    
    // Remove timestamps outside the rate limit window
    while (_scanTimestamps.isNotEmpty && 
           now.difference(_scanTimestamps.first) > _rateLimitWindow) {
      _scanTimestamps.removeFirst();
    }
    
    // Check if we're under the rate limit
    if (_scanTimestamps.length >= _maxUrlsPerSecond) {
      _scansRateLimited++;
      debugPrint('Rate limit exceeded: ${_scanTimestamps.length} scans in last second');
      return false;
    }
    
    // Record this scan timestamp
    _scanTimestamps.addLast(now);
    return true;
  }

  /// Executes a scan with timeout protection
  Future<T> executeScanWithTimeout<T>({
    required String url,
    required Future<T> Function() scanFunction,
    Duration? customTimeout,
  }) async {
    final timeout = customTimeout ?? _maxScanTimeout;
    final completer = Completer<T>();
    
    // Track active scan
    _activeScanCompleters[url] = Completer<void>();
    
    // Set up timeout timer
    final timeoutTimer = Timer(timeout, () {
      if (!completer.isCompleted) {
        _scansTimedOut++;
        debugPrint('Scan timeout for URL: $url after ${timeout.inSeconds}s');
        completer.completeError(ScanTimeoutException(url, timeout));
      }
      _cleanupScan(url);
    });
    
    _activeScanTimeouts[url] = timeoutTimer;
    
    try {
      // Execute the scan function
      final result = await scanFunction();
      
      // Complete successfully if not already timed out
      if (!completer.isCompleted) {
        completer.complete(result);
      }
      
      return result;
    } catch (e) {
      // Complete with error if not already timed out
      if (!completer.isCompleted) {
        completer.completeError(e);
      }
      rethrow;
    } finally {
      _cleanupScan(url);
    }
  }

  /// Registers a new overlay for memory management
  void registerOverlay(String url, {
    required String overlayId,
    required DateTime createdAt,
    Map<String, dynamic>? metadata,
  }) {
    _overlaysCreated++;
    
    // Enforce overlay limit
    if (_activeOverlays.length >= _maxActiveOverlays) {
      _cleanupOldestOverlays(1);
    }
    
    _activeOverlays[url] = OverlayInfo(
      overlayId: overlayId,
      url: url,
      createdAt: createdAt,
      lastAccessedAt: createdAt,
      metadata: metadata ?? {},
    );
    
    debugPrint('Registered overlay for $url (total: ${_activeOverlays.length})');
  }

  /// Updates overlay access time for LRU management
  void updateOverlayAccess(String url) {
    final overlay = _activeOverlays[url];
    if (overlay != null) {
      _activeOverlays[url] = overlay.copyWith(
        lastAccessedAt: DateTime.now(),
      );
    }
  }

  /// Unregisters an overlay
  void unregisterOverlay(String url) {
    if (_activeOverlays.remove(url) != null) {
      _overlaysCleanedUp++;
      debugPrint('Unregistered overlay for $url (remaining: ${_activeOverlays.length})');
    }
  }

  /// Gets current overlay count
  int get activeOverlayCount => _activeOverlays.length;

  /// Gets performance metrics
  PerformanceMetrics getMetrics() {
    return PerformanceMetrics(
      totalScansRequested: _totalScansRequested,
      scansRateLimited: _scansRateLimited,
      scansTimedOut: _scansTimedOut,
      overlaysCreated: _overlaysCreated,
      overlaysCleanedUp: _overlaysCleanedUp,
      activeOverlays: _activeOverlays.length,
      activeScanTimeouts: _activeScanTimeouts.length,
      rateLimitUtilization: _scanTimestamps.length / _maxUrlsPerSecond,
    );
  }

  /// Resets performance metrics
  void resetMetrics() {
    _totalScansRequested = 0;
    _scansRateLimited = 0;
    _scansTimedOut = 0;
    _overlaysCreated = 0;
    _overlaysCleanedUp = 0;
  }

  /// Cleans up resources
  void dispose() {
    _overlayCleanupTimer?.cancel();
    
    // Cancel all active scan timeouts
    for (final timer in _activeScanTimeouts.values) {
      timer.cancel();
    }
    _activeScanTimeouts.clear();
    
    // Complete all pending scan completers
    for (final completer in _activeScanCompleters.values) {
      if (!completer.isCompleted) {
        completer.complete();
      }
    }
    _activeScanCompleters.clear();
    
    _activeOverlays.clear();
    _scanTimestamps.clear();
  }

  /// Cleans up a specific scan operation
  void _cleanupScan(String url) {
    _activeScanTimeouts[url]?.cancel();
    _activeScanTimeouts.remove(url);
    
    final completer = _activeScanCompleters.remove(url);
    if (completer != null && !completer.isCompleted) {
      completer.complete();
    }
  }

  /// Starts the overlay cleanup timer
  void _startOverlayCleanupTimer() {
    _overlayCleanupTimer = Timer.periodic(_overlayCleanupInterval, (_) {
      _performOverlayCleanup();
    });
  }

  /// Performs periodic overlay cleanup
  void _performOverlayCleanup() {
    final now = DateTime.now();
    final overlaysToRemove = <String>[];
    
    // Find overlays that haven't been accessed recently
    for (final entry in _activeOverlays.entries) {
      final overlay = entry.value;
      final timeSinceAccess = now.difference(overlay.lastAccessedAt);
      
      // Remove overlays not accessed in the last 10 minutes
      if (timeSinceAccess > const Duration(minutes: 10)) {
        overlaysToRemove.add(entry.key);
      }
    }
    
    // Remove old overlays
    for (final url in overlaysToRemove) {
      unregisterOverlay(url);
    }
    
    if (overlaysToRemove.isNotEmpty) {
      debugPrint('Cleaned up ${overlaysToRemove.length} inactive overlays');
    }
  }

  /// Cleans up the oldest overlays to make room for new ones
  void _cleanupOldestOverlays(int count) {
    if (_activeOverlays.isEmpty) return;
    
    // Sort overlays by last accessed time (oldest first)
    final sortedOverlays = _activeOverlays.entries.toList()
      ..sort((a, b) => a.value.lastAccessedAt.compareTo(b.value.lastAccessedAt));
    
    // Remove the oldest overlays
    final toRemove = sortedOverlays.take(count);
    for (final entry in toRemove) {
      unregisterOverlay(entry.key);
    }
    
    debugPrint('Cleaned up $count oldest overlays to make room');
  }
}

/// Information about an active overlay
class OverlayInfo {
  final String overlayId;
  final String url;
  final DateTime createdAt;
  final DateTime lastAccessedAt;
  final Map<String, dynamic> metadata;

  const OverlayInfo({
    required this.overlayId,
    required this.url,
    required this.createdAt,
    required this.lastAccessedAt,
    required this.metadata,
  });

  /// Creates a copy with updated values
  OverlayInfo copyWith({
    String? overlayId,
    String? url,
    DateTime? createdAt,
    DateTime? lastAccessedAt,
    Map<String, dynamic>? metadata,
  }) {
    return OverlayInfo(
      overlayId: overlayId ?? this.overlayId,
      url: url ?? this.url,
      createdAt: createdAt ?? this.createdAt,
      lastAccessedAt: lastAccessedAt ?? this.lastAccessedAt,
      metadata: metadata ?? this.metadata,
    );
  }

  /// Gets the age of this overlay
  Duration get age => DateTime.now().difference(createdAt);

  /// Gets the time since last access
  Duration get timeSinceAccess => DateTime.now().difference(lastAccessedAt);
}

/// Performance metrics data class
class PerformanceMetrics {
  final int totalScansRequested;
  final int scansRateLimited;
  final int scansTimedOut;
  final int overlaysCreated;
  final int overlaysCleanedUp;
  final int activeOverlays;
  final int activeScanTimeouts;
  final double rateLimitUtilization;

  const PerformanceMetrics({
    required this.totalScansRequested,
    required this.scansRateLimited,
    required this.scansTimedOut,
    required this.overlaysCreated,
    required this.overlaysCleanedUp,
    required this.activeOverlays,
    required this.activeScanTimeouts,
    required this.rateLimitUtilization,
  });

  /// Gets the success rate (percentage of scans that completed successfully)
  double get successRate {
    if (totalScansRequested == 0) return 100.0;
    final successful = totalScansRequested - scansRateLimited - scansTimedOut;
    return (successful / totalScansRequested) * 100;
  }

  /// Gets the timeout rate (percentage of scans that timed out)
  double get timeoutRate {
    if (totalScansRequested == 0) return 0.0;
    return (scansTimedOut / totalScansRequested) * 100;
  }

  /// Gets the rate limit hit rate (percentage of scans that were rate limited)
  double get rateLimitHitRate {
    if (totalScansRequested == 0) return 0.0;
    return (scansRateLimited / totalScansRequested) * 100;
  }

  /// Converts to JSON for logging/monitoring
  Map<String, dynamic> toJson() {
    return {
      'totalScansRequested': totalScansRequested,
      'scansRateLimited': scansRateLimited,
      'scansTimedOut': scansTimedOut,
      'overlaysCreated': overlaysCreated,
      'overlaysCleanedUp': overlaysCleanedUp,
      'activeOverlays': activeOverlays,
      'activeScanTimeouts': activeScanTimeouts,
      'rateLimitUtilization': rateLimitUtilization,
      'successRate': successRate,
      'timeoutRate': timeoutRate,
      'rateLimitHitRate': rateLimitHitRate,
    };
  }

  @override
  String toString() {
    return 'PerformanceMetrics('
           'scans: $totalScansRequested, '
           'success: ${successRate.toStringAsFixed(1)}%, '
           'timeouts: $scansTimedOut, '
           'rate limited: $scansRateLimited, '
           'overlays: $activeOverlays)';
  }
}

/// Exception thrown when a scan operation times out
class ScanTimeoutException implements Exception {
  final String url;
  final Duration timeout;

  const ScanTimeoutException(this.url, this.timeout);

  @override
  String toString() {
    return 'ScanTimeoutException: Scan for $url timed out after ${timeout.inSeconds}s';
  }
}