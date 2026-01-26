import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Custom API client for domain safety checking
/// 
/// This client connects to your custom API endpoint instead of Google Safe Browsing
/// API endpoint: http://113.160.225.173:8001/infer/
class SafeBrowsingClient {
  static SafeBrowsingClient? _instance;
  static SafeBrowsingClient get instance => _instance ??= SafeBrowsingClient._();
  
  SafeBrowsingClient._();

  // Custom API configuration
  static const String _baseUrl = 'http://113.160.225.173:8001/infer/';
  static const String _modelRelease = 'release_v1';
  static const String _cacheKey = 'custom_api_cache';
  static const Duration _defaultCacheTtl = Duration(hours: 6);
  static const Duration _requestTimeout = Duration(seconds: 10);
  
  http.Client? _httpClient;
  SharedPreferences? _prefs;
  final Map<String, CachedSafeBrowsingResult> _cache = {};
  bool _isInitialized = false;
  
  // Rate limiting
  DateTime? _lastRequest;
  int _requestCount = 0;
  static const int _maxRequestsPerMinute = 60;

  /// Initialize the Safe Browsing client
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      _httpClient = http.Client();
      _prefs = await SharedPreferences.getInstance();
      await _loadCache();
      _isInitialized = true;
    } catch (e) {
      debugPrint('Failed to initialize SafeBrowsingClient: $e');
      _httpClient = http.Client();
      _isInitialized = true;
    }
  }

  /// Check URL with Google Safe Browsing API
  Future<SafeBrowsingResult> checkUrl(String url) async {
    if (!_isInitialized) {
      await initialize();
    }

    try {
      // Check cache first
      final cachedResult = _getCachedResult(url);
      if (cachedResult != null) {
        return cachedResult;
      }

      // Check rate limiting
      if (!_canMakeRequest()) {
        return SafeBrowsingResult(
          url: url,
          threatLevel: ThreatLevel.safe,
          threatTypes: [],
          confidence: 0.1,
          source: 'rate_limited',
          description: 'Rate limited - assumed safe',
          timestamp: DateTime.now(),
        );
      }

      // Make API request
      final result = await _makeApiRequest(url);
      
      // Cache the result
      await _cacheResult(url, result);
      
      return result;

    } catch (e) {
      debugPrint('Error checking URL with Safe Browsing API: $e');
      return SafeBrowsingResult(
        url: url,
        threatLevel: ThreatLevel.safe,
        threatTypes: [],
        confidence: 0.1,
        source: 'error',
        description: 'API error - assumed safe: $e',
        timestamp: DateTime.now(),
      );
    }
  }

  /// Check multiple URLs in batch
  Future<List<SafeBrowsingResult>> checkUrls(List<String> urls) async {
    if (!_isInitialized) {
      await initialize();
    }

    final results = <SafeBrowsingResult>[];
    final uncachedUrls = <String>[];

    // Check cache for all URLs first
    for (final url in urls) {
      final cachedResult = _getCachedResult(url);
      if (cachedResult != null) {
        results.add(cachedResult);
      } else {
        uncachedUrls.add(url);
      }
    }

    // Batch check uncached URLs
    if (uncachedUrls.isNotEmpty && _canMakeRequest()) {
      try {
        final batchResults = await _makeBatchApiRequest(uncachedUrls);
        results.addAll(batchResults);
        
        // Cache batch results
        for (final result in batchResults) {
          await _cacheResult(result.url, result);
        }
      } catch (e) {
        debugPrint('Error in batch URL check: $e');
        // Add safe results for uncached URLs on error
        for (final url in uncachedUrls) {
          results.add(SafeBrowsingResult(
            url: url,
            threatLevel: ThreatLevel.safe,
            threatTypes: [],
            confidence: 0.1,
            source: 'batch_error',
            description: 'Batch API error - assumed safe',
            timestamp: DateTime.now(),
          ));
        }
      }
    }

    return results;
  }

  /// Get cache statistics
  Future<SafeBrowsingCacheStats> getCacheStatistics() async {
    if (!_isInitialized) await initialize();
    
    final now = DateTime.now();
    int expiredCount = 0;
    int dangerousCount = 0;
    int warningCount = 0;
    int safeCount = 0;

    for (final cached in _cache.values) {
      if (now.isAfter(cached.expiresAt)) {
        expiredCount++;
      }
      
      switch (cached.result.threatLevel) {
        case ThreatLevel.dangerous:
          dangerousCount++;
          break;
        case ThreatLevel.warning:
          warningCount++;
          break;
        case ThreatLevel.safe:
          safeCount++;
          break;
      }
    }

    return SafeBrowsingCacheStats(
      totalEntries: _cache.length,
      expiredEntries: expiredCount,
      activeEntries: _cache.length - expiredCount,
      dangerousEntries: dangerousCount,
      warningEntries: warningCount,
      safeEntries: safeCount,
    );
  }

  /// Clear cache
  Future<void> clearCache() async {
    _cache.clear();
    await _saveCache();
  }

  /// Clean expired cache entries
  Future<void> cleanExpiredCache() async {
    final now = DateTime.now();
    final expiredKeys = <String>[];
    
    for (final entry in _cache.entries) {
      if (now.isAfter(entry.value.expiresAt)) {
        expiredKeys.add(entry.key);
      }
    }
    
    for (final key in expiredKeys) {
      _cache.remove(key);
    }
    
    if (expiredKeys.isNotEmpty) {
      await _saveCache();
    }
  }

  /// Dispose resources
  void dispose() {
    _httpClient?.close();
  }

  /// Check if we can make a request (rate limiting)
  bool _canMakeRequest() {
    final now = DateTime.now();
    
    // Reset counter if more than a minute has passed
    if (_lastRequest == null || now.difference(_lastRequest!).inMinutes >= 1) {
      _requestCount = 0;
      _lastRequest = now;
    }
    
    return _requestCount < _maxRequestsPerMinute;
  }

  /// Get cached result if available and not expired
  SafeBrowsingResult? _getCachedResult(String url) {
    final cached = _cache[url];
    if (cached == null) return null;
    
    if (DateTime.now().isAfter(cached.expiresAt)) {
      _cache.remove(url);
      return null;
    }
    
    return cached.result;
  }

  /// Make API request for single URL using custom API
  Future<SafeBrowsingResult> _makeApiRequest(String url) async {
    _requestCount++;
    _lastRequest = DateTime.now();

    // Build query parameters
    final uri = Uri.parse(_baseUrl).replace(queryParameters: {
      'domain': url,
      'model_release': _modelRelease,
    });

    debugPrint('🌐 Making API request to: $uri');

    final response = await _httpClient!.get(
      uri,
      headers: {
        'Accept': 'application/json',
        'User-Agent': 'ShieldNet-App/1.0.0',
      },
    ).timeout(_requestTimeout);

    debugPrint('📡 API Response Status: ${response.statusCode}');
    debugPrint('📡 API Response Body: ${response.body}');

    if (response.statusCode == 200) {
      final data = json.decode(response.body) as Map<String, dynamic>;
      debugPrint('📊 Parsed API Data: $data');
      
      final result = _parseCustomApiResponse(data, url);
      debugPrint('✅ Final SafeBrowsingResult: domain=${result.url}, threatLevel=${result.threatLevel}, description=${result.description}');
      
      return result;
    } else if (response.statusCode == 429) {
      // Rate limited
      debugPrint('⚠️ Rate limited by custom API');
      throw SafeBrowsingException('Rate limited by custom API');
    } else {
      debugPrint('❌ API Error: ${response.statusCode} - ${response.body}');
      throw SafeBrowsingException('API returned ${response.statusCode}: ${response.body}');
    }
  }

  /// Make batch API request for multiple URLs using custom API
  Future<List<SafeBrowsingResult>> _makeBatchApiRequest(List<String> urls) async {
    _requestCount++;
    _lastRequest = DateTime.now();

    // Custom API doesn't support batch requests, so we'll make individual requests
    final results = <SafeBrowsingResult>[];
    
    for (final url in urls) {
      try {
        // Build query parameters for each URL
        final uri = Uri.parse(_baseUrl).replace(queryParameters: {
          'domain': url,
          'model_release': _modelRelease,
        });

        final response = await _httpClient!.get(
          uri,
          headers: {
            'Accept': 'application/json',
            'User-Agent': 'ShieldNet-App/1.0.0',
          },
        ).timeout(_requestTimeout);

        debugPrint('🔄 Batch API request for: $url');
        debugPrint('🌐 Request URI: $uri');
        debugPrint('📡 Response Status: ${response.statusCode}');
        debugPrint('📡 Response Body: ${response.body}');


        if (response.statusCode == 200) {
          final data = json.decode(response.body) as Map<String, dynamic>;
          results.add(_parseCustomApiResponse(data, url));
        } else {
          // Add safe result for failed requests
          results.add(SafeBrowsingResult(
            url: url,
            threatLevel: ThreatLevel.safe,
            threatTypes: [],
            confidence: 0.1,
            source: 'custom_api_error',
            description: 'API request failed - assumed safe',
            timestamp: DateTime.now(),
          ));
        }
      } catch (e) {
        // Add safe result for exceptions
        results.add(SafeBrowsingResult(
          url: url,
          threatLevel: ThreatLevel.safe,
          threatTypes: [],
          confidence: 0.1,
          source: 'custom_api_error',
          description: 'API request error: $e',
          timestamp: DateTime.now(),
        ));
      }
    }

    return results;
  }

  /// Parse custom API response
  SafeBrowsingResult _parseCustomApiResponse(Map<String, dynamic> data, String url) {
    debugPrint('🔍 Parsing API response for URL: $url');
    debugPrint('🔍 Raw response data: $data');
    
    final domain = data['domain'] as String? ?? url;
    final result = data['result'] as int? ?? 0;
    final typeDomain = data['typeDomain'] as String? ?? '';
    final note = data['note'] as List<dynamic>? ?? [];
    final isActive = data['isActive'] as int? ?? 1;
    
    debugPrint('🔍 Extracted - domain: $domain, result: $result, typeDomain: $typeDomain, isActive: $isActive');
    debugPrint('🔍 Notes: $note');
    
    // Map result to threat level based on actual API behavior
    ThreatLevel threatLevel;
    String description;
    double confidence;
    
    if (result == 0 || result == 21) {
      // result = 0: safe, result = 21: unlicensed news (still safe to browse)
      threatLevel = ThreatLevel.safe;
      description = result == 0 ? 'Domain is safe (result=$result)' : 'Domain is safe - unlicensed news (result=$result)';
      confidence = 0.9;
      debugPrint('✅ Result: SAFE (result=$result)');
    } else if (result == 1) {
      threatLevel = ThreatLevel.dangerous;
      description = 'Domain is dangerous (result=$result)';
      confidence = 0.95;
      debugPrint('⚠️ Result: DANGEROUS (result=$result)');
    } else {
      // Other result codes - treat as warning
      threatLevel = ThreatLevel.warning;
      description = 'Domain has issues: $typeDomain (result=$result)';
      confidence = 0.7;
      debugPrint('⚠️ Result: WARNING (result=$result, type=$typeDomain)');
    }

    final safeBrowsingResult = SafeBrowsingResult(
      url: domain,
      threatLevel: threatLevel,
      threatTypes: result == 1 ? ['DANGEROUS'] : [],
      confidence: confidence,
      source: 'custom_api',
      description: description,
      timestamp: DateTime.now(),
    );
    
    debugPrint('📋 Created SafeBrowsingResult: threatLevel=${safeBrowsingResult.threatLevel}, description=${safeBrowsingResult.description}');
    return safeBrowsingResult;
  }

  /// Cache result
  Future<void> _cacheResult(String url, SafeBrowsingResult result) async {
    // Determine cache TTL based on threat level
    Duration ttl;
    switch (result.threatLevel) {
      case ThreatLevel.dangerous:
        ttl = const Duration(days: 7); // Cache dangerous results longer
        break;
      case ThreatLevel.warning:
        ttl = const Duration(days: 3); // Cache warnings for medium time
        break;
      case ThreatLevel.safe:
        ttl = _defaultCacheTtl; // Cache safe results for default time
        break;
    }

    _cache[url] = CachedSafeBrowsingResult(
      result: result,
      expiresAt: DateTime.now().add(ttl),
    );

    await _saveCache();
  }

  /// Load cache from storage
  Future<void> _loadCache() async {
    try {
      final cacheData = _prefs?.getString(_cacheKey);
      if (cacheData != null) {
        final data = json.decode(cacheData) as Map<String, dynamic>;
        _cache.clear();
        
        for (final entry in data.entries) {
          try {
            _cache[entry.key] = CachedSafeBrowsingResult.fromJson(
              entry.value as Map<String, dynamic>
            );
          } catch (e) {
            debugPrint('Error parsing cached Safe Browsing result: $e');
          }
        }
      }
    } catch (e) {
      debugPrint('Error loading Safe Browsing cache: $e');
    }
  }

  /// Save cache to storage
  Future<void> _saveCache() async {
    try {
      final data = <String, dynamic>{};
      for (final entry in _cache.entries) {
        data[entry.key] = entry.value.toJson();
      }
      await _prefs?.setString(_cacheKey, json.encode(data));
    } catch (e) {
      debugPrint('Error saving Safe Browsing cache: $e');
    }
  }
}

/// Safe Browsing result
class SafeBrowsingResult {
  final String url;
  final ThreatLevel threatLevel;
  final List<String> threatTypes;
  final double confidence;
  final String source;
  final String description;
  final DateTime timestamp;

  const SafeBrowsingResult({
    required this.url,
    required this.threatLevel,
    required this.threatTypes,
    required this.confidence,
    required this.source,
    required this.description,
    required this.timestamp,
  });

  bool get isSafe => threatLevel == ThreatLevel.safe;
  bool get isWarning => threatLevel == ThreatLevel.warning;
  bool get isDangerous => threatLevel == ThreatLevel.dangerous;

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'url': url,
      'threatLevel': threatLevel.name,
      'threatTypes': threatTypes,
      'confidence': confidence,
      'source': source,
      'description': description,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  /// Create from JSON
  factory SafeBrowsingResult.fromJson(Map<String, dynamic> json) {
    return SafeBrowsingResult(
      url: json['url'] as String,
      threatLevel: ThreatLevel.values.firstWhere(
        (l) => l.name == json['threatLevel'],
        orElse: () => ThreatLevel.safe,
      ),
      threatTypes: (json['threatTypes'] as List<dynamic>).cast<String>(),
      confidence: (json['confidence'] as num).toDouble(),
      source: json['source'] as String,
      description: json['description'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }
}

/// Cached Safe Browsing result with expiration
class CachedSafeBrowsingResult {
  final SafeBrowsingResult result;
  final DateTime expiresAt;

  const CachedSafeBrowsingResult({
    required this.result,
    required this.expiresAt,
  });

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'result': result.toJson(),
      'expiresAt': expiresAt.toIso8601String(),
    };
  }

  /// Create from JSON
  factory CachedSafeBrowsingResult.fromJson(Map<String, dynamic> json) {
    return CachedSafeBrowsingResult(
      result: SafeBrowsingResult.fromJson(json['result'] as Map<String, dynamic>),
      expiresAt: DateTime.parse(json['expiresAt'] as String),
    );
  }
}

/// Safe Browsing cache statistics
class SafeBrowsingCacheStats {
  final int totalEntries;
  final int expiredEntries;
  final int activeEntries;
  final int dangerousEntries;
  final int warningEntries;
  final int safeEntries;

  const SafeBrowsingCacheStats({
    required this.totalEntries,
    required this.expiredEntries,
    required this.activeEntries,
    required this.dangerousEntries,
    required this.warningEntries,
    required this.safeEntries,
  });

  Map<String, dynamic> toJson() {
    return {
      'totalEntries': totalEntries,
      'expiredEntries': expiredEntries,
      'activeEntries': activeEntries,
      'dangerousEntries': dangerousEntries,
      'warningEntries': warningEntries,
      'safeEntries': safeEntries,
    };
  }
}

/// Threat level enumeration
enum ThreatLevel {
  safe,
  warning,
  dangerous,
}

/// Safe Browsing exception
class SafeBrowsingException implements Exception {
  final String message;
  
  const SafeBrowsingException(this.message);
  
  @override
  String toString() => 'SafeBrowsingException: $message';
}