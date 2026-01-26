import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../utils/logger.dart';

/// High-performance translation cache service with memory optimization
class TranslationCacheService {
  static final TranslationCacheService _instance = TranslationCacheService._internal();
  factory TranslationCacheService() => _instance;
  TranslationCacheService._internal();

  // Cache storage
  final Map<String, Map<String, dynamic>> _translationCache = {};
  final Map<String, DateTime> _cacheTimestamps = {};
  final Map<String, int> _accessCounts = {};
  
  // Performance metrics
  int _cacheHits = 0;
  int _cacheMisses = 0;
  int _totalRequests = 0;
  final List<Duration> _loadTimes = [];
  
  // Configuration
  static const int _maxCacheSize = 10; // Maximum number of locales to cache
  static const Duration _cacheExpiry = Duration(hours: 24); // Cache expiry time
  static const int _maxLoadTimeHistory = 100; // Maximum load time samples to keep
  
  /// Load and cache translations for a specific locale
  Future<Map<String, dynamic>?> loadTranslations(String languageCode) async {
    final stopwatch = Stopwatch()..start();
    _totalRequests++;
    
    try {
      // Check cache first
      if (_translationCache.containsKey(languageCode)) {
        final cacheTime = _cacheTimestamps[languageCode];
        if (cacheTime != null && DateTime.now().difference(cacheTime) < _cacheExpiry) {
          _cacheHits++;
          _accessCounts[languageCode] = (_accessCounts[languageCode] ?? 0) + 1;
          
          AppLogger.debug('Translation cache hit for $languageCode');
          return _translationCache[languageCode];
        } else {
          // Cache expired, remove it
          _removeFromCache(languageCode);
          AppLogger.debug('Translation cache expired for $languageCode');
        }
      }
      
      _cacheMisses++;
      AppLogger.debug('Translation cache miss for $languageCode, loading from assets');
      
      // Load from assets
      final translations = await _loadFromAssets(languageCode);
      if (translations != null) {
        _addToCache(languageCode, translations);
      }
      
      return translations;
      
    } catch (e) {
      AppLogger.error('Failed to load translations for $languageCode: $e');
      return null;
    } finally {
      stopwatch.stop();
      _recordLoadTime(stopwatch.elapsed);
      
      AppLogger.debug('Translation load completed in ${stopwatch.elapsedMilliseconds}ms');
    }
  }
  
  /// Load translations from assets
  Future<Map<String, dynamic>?> _loadFromAssets(String languageCode) async {
    try {
      final assetPath = 'assets/translations/$languageCode.json';
      final jsonString = await rootBundle.loadString(assetPath);
      final Map<String, dynamic> translations = json.decode(jsonString);
      
      AppLogger.info('Loaded ${translations.keys.length} translation keys for $languageCode');
      return translations;
      
    } catch (e) {
      AppLogger.error('Failed to load translation file for $languageCode: $e');
      return null;
    }
  }
  
  /// Add translations to cache with memory management
  void _addToCache(String languageCode, Map<String, dynamic> translations) {
    // Check if we need to evict old entries
    if (_translationCache.length >= _maxCacheSize) {
      _evictLeastRecentlyUsed();
    }
    
    _translationCache[languageCode] = translations;
    _cacheTimestamps[languageCode] = DateTime.now();
    _accessCounts[languageCode] = 1;
    
    AppLogger.debug('Added $languageCode to translation cache (${_translationCache.length}/$_maxCacheSize)');
  }
  
  /// Remove translations from cache
  void _removeFromCache(String languageCode) {
    _translationCache.remove(languageCode);
    _cacheTimestamps.remove(languageCode);
    _accessCounts.remove(languageCode);
    
    AppLogger.debug('Removed $languageCode from translation cache');
  }
  
  /// Evict least recently used cache entry
  void _evictLeastRecentlyUsed() {
    if (_translationCache.isEmpty) return;
    
    // Find the least recently used entry
    String? lruKey;
    DateTime? oldestTime;
    int minAccessCount = double.maxFinite.toInt();
    
    for (final entry in _cacheTimestamps.entries) {
      final accessCount = _accessCounts[entry.key] ?? 0;
      
      // Prioritize by access count, then by timestamp
      if (accessCount < minAccessCount || 
          (accessCount == minAccessCount && (oldestTime == null || entry.value.isBefore(oldestTime)))) {
        lruKey = entry.key;
        oldestTime = entry.value;
        minAccessCount = accessCount;
      }
    }
    
    if (lruKey != null) {
      AppLogger.debug('Evicting LRU cache entry: $lruKey (access count: $minAccessCount)');
      _removeFromCache(lruKey);
    }
  }
  
  /// Record load time for performance monitoring
  void _recordLoadTime(Duration loadTime) {
    _loadTimes.add(loadTime);
    
    // Keep only recent load times to prevent memory growth
    if (_loadTimes.length > _maxLoadTimeHistory) {
      _loadTimes.removeAt(0);
    }
  }
  
  /// Get cached translation for a specific key
  String? getCachedTranslation(String languageCode, String key) {
    final translations = _translationCache[languageCode];
    if (translations == null) return null;
    
    // Navigate through nested keys (e.g., "common.buttons.save")
    final keyParts = key.split('.');
    dynamic current = translations;
    
    for (final part in keyParts) {
      if (current is Map<String, dynamic> && current.containsKey(part)) {
        current = current[part];
      } else {
        return null;
      }
    }
    
    return current is String ? current : null;
  }
  
  /// Preload translations for multiple locales
  Future<void> preloadTranslations(List<String> languageCodes) async {
    AppLogger.info('Preloading translations for ${languageCodes.length} locales');
    
    final futures = languageCodes.map((code) => loadTranslations(code));
    await Future.wait(futures);
    
    AppLogger.info('Preloading completed');
  }
  
  /// Clear all cached translations
  void clearCache() {
    final cacheSize = _translationCache.length;
    
    _translationCache.clear();
    _cacheTimestamps.clear();
    _accessCounts.clear();
    
    AppLogger.info('Cleared translation cache ($cacheSize entries)');
  }
  
  /// Get cache performance metrics
  CachePerformanceMetrics getPerformanceMetrics() {
    final hitRate = _totalRequests > 0 ? (_cacheHits / _totalRequests) * 100.0 : 0.0;
    
    Duration? averageLoadTime;
    Duration? maxLoadTime;
    Duration? minLoadTime;
    
    if (_loadTimes.isNotEmpty) {
      final totalMs = _loadTimes.fold<int>(0, (sum, time) => sum + time.inMicroseconds);
      averageLoadTime = Duration(microseconds: totalMs ~/ _loadTimes.length);
      
      maxLoadTime = _loadTimes.reduce((a, b) => a > b ? a : b);
      minLoadTime = _loadTimes.reduce((a, b) => a < b ? a : b);
    }
    
    return CachePerformanceMetrics(
      cacheHits: _cacheHits,
      cacheMisses: _cacheMisses,
      totalRequests: _totalRequests,
      hitRate: hitRate,
      cachedLocales: _translationCache.keys.toList(),
      cacheSize: _translationCache.length,
      maxCacheSize: _maxCacheSize,
      averageLoadTime: averageLoadTime,
      maxLoadTime: maxLoadTime,
      minLoadTime: minLoadTime,
      memoryUsageEstimate: _estimateMemoryUsage(),
    );
  }
  
  /// Estimate memory usage of cached translations
  int _estimateMemoryUsage() {
    int totalSize = 0;
    
    for (final translations in _translationCache.values) {
      totalSize += _estimateMapSize(translations);
    }
    
    return totalSize;
  }
  
  /// Estimate size of a translation map in bytes
  int _estimateMapSize(Map<String, dynamic> map) {
    int size = 0;
    
    void estimateValue(dynamic value) {
      if (value is String) {
        size += value.length * 2; // Approximate UTF-16 encoding
      } else if (value is Map<String, dynamic>) {
        for (final entry in value.entries) {
          size += entry.key.length * 2;
          estimateValue(entry.value);
        }
      } else if (value is List) {
        for (final item in value) {
          estimateValue(item);
        }
      }
    }
    
    estimateValue(map);
    return size;
  }
  
  /// Get cache health status
  CacheHealthStatus getCacheHealth() {
    final metrics = getPerformanceMetrics();
    
    // Determine health based on hit rate and performance
    CacheHealthLevel healthLevel;
    List<String> issues = [];
    List<String> recommendations = [];
    
    if (metrics.hitRate >= 80) {
      healthLevel = CacheHealthLevel.excellent;
    } else if (metrics.hitRate >= 60) {
      healthLevel = CacheHealthLevel.good;
      recommendations.add('Consider preloading frequently used translations');
    } else if (metrics.hitRate >= 40) {
      healthLevel = CacheHealthLevel.fair;
      issues.add('Low cache hit rate (${metrics.hitRate.toStringAsFixed(1)}%)');
      recommendations.add('Review translation loading patterns');
    } else {
      healthLevel = CacheHealthLevel.poor;
      issues.add('Very low cache hit rate (${metrics.hitRate.toStringAsFixed(1)}%)');
      recommendations.add('Consider increasing cache size or reviewing usage patterns');
    }
    
    // Check load times
    if (metrics.averageLoadTime != null && metrics.averageLoadTime!.inMilliseconds > 100) {
      issues.add('Slow average load time (${metrics.averageLoadTime!.inMilliseconds}ms)');
      recommendations.add('Consider optimizing translation file sizes');
    }
    
    // Check memory usage
    if (metrics.memoryUsageEstimate > 1024 * 1024) { // 1MB
      issues.add('High memory usage (${(metrics.memoryUsageEstimate / 1024 / 1024).toStringAsFixed(1)}MB)');
      recommendations.add('Consider reducing cache size or translation file sizes');
    }
    
    return CacheHealthStatus(
      level: healthLevel,
      issues: issues,
      recommendations: recommendations,
      metrics: metrics,
    );
  }
  
  /// Reset performance metrics
  void resetMetrics() {
    _cacheHits = 0;
    _cacheMisses = 0;
    _totalRequests = 0;
    _loadTimes.clear();
    
    AppLogger.info('Translation cache metrics reset');
  }
}

/// Cache performance metrics
class CachePerformanceMetrics {
  final int cacheHits;
  final int cacheMisses;
  final int totalRequests;
  final double hitRate;
  final List<String> cachedLocales;
  final int cacheSize;
  final int maxCacheSize;
  final Duration? averageLoadTime;
  final Duration? maxLoadTime;
  final Duration? minLoadTime;
  final int memoryUsageEstimate;
  
  const CachePerformanceMetrics({
    required this.cacheHits,
    required this.cacheMisses,
    required this.totalRequests,
    required this.hitRate,
    required this.cachedLocales,
    required this.cacheSize,
    required this.maxCacheSize,
    required this.averageLoadTime,
    required this.maxLoadTime,
    required this.minLoadTime,
    required this.memoryUsageEstimate,
  });
  
  @override
  String toString() {
    return 'CacheMetrics(hits: $cacheHits, misses: $cacheMisses, '
           'hitRate: ${hitRate.toStringAsFixed(1)}%, '
           'avgLoadTime: ${averageLoadTime?.inMilliseconds}ms)';
  }
}

/// Cache health status levels
enum CacheHealthLevel {
  excellent,
  good,
  fair,
  poor,
}

/// Cache health status
class CacheHealthStatus {
  final CacheHealthLevel level;
  final List<String> issues;
  final List<String> recommendations;
  final CachePerformanceMetrics metrics;
  
  const CacheHealthStatus({
    required this.level,
    required this.issues,
    required this.recommendations,
    required this.metrics,
  });
  
  bool get isHealthy => level == CacheHealthLevel.excellent || level == CacheHealthLevel.good;
  
  @override
  String toString() {
    return 'CacheHealth(level: $level, issues: ${issues.length}, recommendations: ${recommendations.length})';
  }
}