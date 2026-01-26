import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/scanned_link.dart';

/// Cache system for storing and retrieving scan results
class ScanCache {
  static ScanCache? _instance;
  static ScanCache get instance => _instance ??= ScanCache._();
  
  ScanCache._();

  static const String _cacheKey = 'link_scanner_cache';
  static const Duration _defaultTTL = Duration(hours: 24);
  static const int _maxCacheSize = 1000;

  SharedPreferences? _prefs;
  Map<String, CacheEntry> _memoryCache = {};
  bool _isInitialized = false;

  /// Initialize the cache system
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      _prefs = await SharedPreferences.getInstance();
      await _loadCacheFromStorage();
      _isInitialized = true;
    } catch (e) {
      debugPrint('Failed to initialize scan cache: $e');
      _isInitialized = true; // Continue with memory-only cache
    }
  }

  /// Stores a scan result in the cache
  Future<void> storeScanResult(ScanResult result, {Duration? ttl}) async {
    if (!_isInitialized) await initialize();
    
    final cacheEntry = CacheEntry(
      result: result,
      timestamp: DateTime.now(),
      ttl: ttl ?? _defaultTTL,
    );

    // Store in memory cache
    _memoryCache[result.url] = cacheEntry;

    // Enforce cache size limit
    await _enforceCacheLimit();

    // Persist to storage
    await _saveCacheToStorage();
  }

  /// Retrieves a scan result from the cache
  Future<ScanResult?> getScanResult(String url) async {
    if (!_isInitialized) await initialize();
    
    final cacheEntry = _memoryCache[url];
    if (cacheEntry == null) return null;

    // Check if entry has expired
    if (cacheEntry.isExpired) {
      await removeScanResult(url);
      return null;
    }

    return cacheEntry.result;
  }

  /// Removes a specific scan result from the cache
  Future<void> removeScanResult(String url) async {
    if (!_isInitialized) await initialize();
    
    _memoryCache.remove(url);
    await _saveCacheToStorage();
  }

  /// Checks if a URL has a cached result
  Future<bool> hasCachedResult(String url) async {
    if (!_isInitialized) await initialize();
    
    final cacheEntry = _memoryCache[url];
    if (cacheEntry == null) return false;
    
    if (cacheEntry.isExpired) {
      await removeScanResult(url);
      return false;
    }
    
    return true;
  }

  /// Gets the age of a cached result
  Duration? getCacheAge(String url) {
    final cacheEntry = _memoryCache[url];
    if (cacheEntry == null || cacheEntry.isExpired) return null;
    
    return DateTime.now().difference(cacheEntry.timestamp);
  }

  /// Clears all expired entries from the cache
  Future<void> cleanupExpiredEntries() async {
    if (!_isInitialized) await initialize();
    
    final expiredUrls = <String>[];
    
    for (final entry in _memoryCache.entries) {
      if (entry.value.isExpired) {
        expiredUrls.add(entry.key);
      }
    }

    for (final url in expiredUrls) {
      _memoryCache.remove(url);
    }

    if (expiredUrls.isNotEmpty) {
      await _saveCacheToStorage();
    }
  }

  /// Clears all cache entries
  Future<void> clearCache() async {
    if (!_isInitialized) await initialize();
    
    _memoryCache.clear();
    await _saveCacheToStorage();
  }

  /// Gets cache statistics
  Future<CacheStatistics> getStatistics() async {
    if (!_isInitialized) await initialize();
    
    await cleanupExpiredEntries();
    
    int safeCount = 0;
    int warningCount = 0;
    int dangerousCount = 0;
    int unknownCount = 0;
    
    for (final entry in _memoryCache.values) {
      switch (entry.result.status) {
        case SafetyStatus.safe:
          safeCount++;
          break;
        case SafetyStatus.warning:
          warningCount++;
          break;
        case SafetyStatus.dangerous:
          dangerousCount++;
          break;
        case SafetyStatus.unknown:
        case SafetyStatus.scanning:
          unknownCount++;
          break;
      }
    }

    return CacheStatistics(
      totalEntries: _memoryCache.length,
      safeCount: safeCount,
      warningCount: warningCount,
      dangerousCount: dangerousCount,
      unknownCount: unknownCount,
      oldestEntry: _getOldestEntryAge(),
      newestEntry: _getNewestEntryAge(),
    );
  }

  /// Gets all cached URLs with their status
  Future<Map<String, SafetyStatus>> getCachedUrls() async {
    if (!_isInitialized) await initialize();
    
    await cleanupExpiredEntries();
    
    final result = <String, SafetyStatus>{};
    for (final entry in _memoryCache.entries) {
      result[entry.key] = entry.value.result.status;
    }
    
    return result;
  }

  /// Preloads cache with common safe domains
  Future<void> preloadSafeDomains() async {
    final safeDomains = [
      'google.com',
      'youtube.com', 
      'facebook.com',
      'twitter.com',
      'instagram.com',
      'linkedin.com',
      'github.com',
      'stackoverflow.com',
      'wikipedia.org',
      'amazon.com',
    ];

    for (final domain in safeDomains) {
      final url = 'https://$domain';
      final result = ScanResult.success(
        url: url,
        status: SafetyStatus.safe,
        threats: [],
        confidence: 0.95,
        scanTime: Duration.zero,
      );
      
      await storeScanResult(result, ttl: const Duration(days: 7));
    }
  }

  /// Loads cache from persistent storage
  Future<void> _loadCacheFromStorage() async {
    if (_prefs == null) return;
    
    try {
      final cacheJson = _prefs!.getString(_cacheKey);
      if (cacheJson == null) return;

      final cacheData = json.decode(cacheJson) as Map<String, dynamic>;
      final entries = cacheData['entries'] as Map<String, dynamic>? ?? {};

      _memoryCache.clear();
      
      for (final entry in entries.entries) {
        try {
          final cacheEntry = CacheEntry.fromJson(entry.value as Map<String, dynamic>);
          if (!cacheEntry.isExpired) {
            _memoryCache[entry.key] = cacheEntry;
          }
        } catch (e) {
          debugPrint('Error loading cache entry ${entry.key}: $e');
        }
      }
    } catch (e) {
      debugPrint('Error loading cache from storage: $e');
      _memoryCache.clear();
    }
  }

  /// Saves cache to persistent storage
  Future<void> _saveCacheToStorage() async {
    if (_prefs == null) return;
    
    try {
      final cacheData = {
        'version': '1.0.0',
        'lastUpdated': DateTime.now().toIso8601String(),
        'entries': _memoryCache.map(
          (key, value) => MapEntry(key, value.toJson()),
        ),
      };

      final cacheJson = json.encode(cacheData);
      await _prefs!.setString(_cacheKey, cacheJson);
    } catch (e) {
      debugPrint('Error saving cache to storage: $e');
    }
  }

  /// Enforces cache size limit by removing oldest entries
  Future<void> _enforceCacheLimit() async {
    if (_memoryCache.length <= _maxCacheSize) return;

    // Sort entries by timestamp (oldest first)
    final sortedEntries = _memoryCache.entries.toList()
      ..sort((a, b) => a.value.timestamp.compareTo(b.value.timestamp));

    // Remove oldest entries until we're under the limit
    final entriesToRemove = _memoryCache.length - _maxCacheSize;
    for (int i = 0; i < entriesToRemove; i++) {
      _memoryCache.remove(sortedEntries[i].key);
    }
  }

  /// Gets the age of the oldest cache entry
  Duration? _getOldestEntryAge() {
    if (_memoryCache.isEmpty) return null;
    
    DateTime? oldest;
    for (final entry in _memoryCache.values) {
      if (oldest == null || entry.timestamp.isBefore(oldest)) {
        oldest = entry.timestamp;
      }
    }
    
    return oldest != null ? DateTime.now().difference(oldest) : null;
  }

  /// Gets the age of the newest cache entry
  Duration? _getNewestEntryAge() {
    if (_memoryCache.isEmpty) return null;
    
    DateTime? newest;
    for (final entry in _memoryCache.values) {
      if (newest == null || entry.timestamp.isAfter(newest)) {
        newest = entry.timestamp;
      }
    }
    
    return newest != null ? DateTime.now().difference(newest) : null;
  }
}

/// Cache entry containing scan result and metadata
class CacheEntry {
  final ScanResult result;
  final DateTime timestamp;
  final Duration ttl;

  const CacheEntry({
    required this.result,
    required this.timestamp,
    required this.ttl,
  });

  /// Checks if this cache entry has expired
  bool get isExpired {
    return DateTime.now().difference(timestamp) > ttl;
  }

  /// Gets the remaining time before expiration
  Duration get timeToExpiry {
    final elapsed = DateTime.now().difference(timestamp);
    final remaining = ttl - elapsed;
    return remaining.isNegative ? Duration.zero : remaining;
  }

  /// Converts cache entry to JSON
  Map<String, dynamic> toJson() {
    return {
      'result': result.toJson(),
      'timestamp': timestamp.toIso8601String(),
      'ttl': ttl.inMilliseconds,
    };
  }

  /// Creates cache entry from JSON
  factory CacheEntry.fromJson(Map<String, dynamic> json) {
    return CacheEntry(
      result: ScanResult.fromJson(json['result'] as Map<String, dynamic>),
      timestamp: DateTime.parse(json['timestamp'] as String),
      ttl: Duration(milliseconds: json['ttl'] as int),
    );
  }
}

/// Cache statistics information
class CacheStatistics {
  final int totalEntries;
  final int safeCount;
  final int warningCount;
  final int dangerousCount;
  final int unknownCount;
  final Duration? oldestEntry;
  final Duration? newestEntry;

  const CacheStatistics({
    required this.totalEntries,
    required this.safeCount,
    required this.warningCount,
    required this.dangerousCount,
    required this.unknownCount,
    this.oldestEntry,
    this.newestEntry,
  });

  /// Gets the cache hit rate (percentage of entries that are safe or have results)
  double get hitRate {
    if (totalEntries == 0) return 0.0;
    final validEntries = safeCount + warningCount + dangerousCount;
    return (validEntries / totalEntries) * 100;
  }

  /// Gets the threat detection rate (percentage of entries that are dangerous or warning)
  double get threatDetectionRate {
    if (totalEntries == 0) return 0.0;
    final threatsDetected = warningCount + dangerousCount;
    return (threatsDetected / totalEntries) * 100;
  }

  /// Converts statistics to JSON
  Map<String, dynamic> toJson() {
    return {
      'totalEntries': totalEntries,
      'safeCount': safeCount,
      'warningCount': warningCount,
      'dangerousCount': dangerousCount,
      'unknownCount': unknownCount,
      'oldestEntry': oldestEntry?.inMilliseconds,
      'newestEntry': newestEntry?.inMilliseconds,
      'hitRate': hitRate,
      'threatDetectionRate': threatDetectionRate,
    };
  }

  @override
  String toString() {
    return 'CacheStatistics(total: $totalEntries, safe: $safeCount, '
           'warning: $warningCount, dangerous: $dangerousCount, '
           'hitRate: ${hitRate.toStringAsFixed(1)}%)';
  }
}