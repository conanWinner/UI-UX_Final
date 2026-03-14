import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'bubble_settings_service.dart';
import 'safe_browsing_client.dart';

/// Enhanced security analyzer for advanced bubble interactions
/// 
/// This analyzer is now the PRIMARY component for URL safety checking:
/// 1. Native Kotlin code extracts URLs from screen using AccessibilityService
/// 2. Flutter receives URLs via method channel
/// 3. SecurityAnalyzer checks URLs using local blacklist + Custom API
/// 4. Results are processed and warnings are shown if needed
/// 
/// This approach provides:
/// - Better control and debugging from Flutter side
/// - Flexible API integration using Flutter packages
/// - Easy customization of threat detection logic
class SecurityAnalyzer {
  static SecurityAnalyzer? _instance;
  static SecurityAnalyzer get instance => _instance ??= SecurityAnalyzer._();
  
  SecurityAnalyzer._();

  LocalBlacklist? _localBlacklist;
  DomainScanService? _safeBrowsingClient;
  ThreatCache? _threatCache;
  bool _isInitialized = false;

  /// Initialize the security analyzer
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      // Initialize local blacklist
      _localBlacklist = LocalBlacklist();
      await _localBlacklist!.initialize();
      
      // Initialize Custom API client
      _safeBrowsingClient = DomainScanService.instance;
      await _safeBrowsingClient!.initialize();
      
      // Initialize threat cache
      _threatCache = ThreatCache();
      await _threatCache!.initialize();
      
      _isInitialized = true;
    } catch (e) {
      debugPrint('Failed to initialize SecurityAnalyzer: $e');
      // Continue with minimal functionality
      _localBlacklist = LocalBlacklist();
      _safeBrowsingClient = DomainScanService.instance;
      _threatCache = ThreatCache();
      _isInitialized = true;
    }
  }

  /// Check URL safety using dual-source validation (local blacklist + API)
  /// First checks whitelist, then local blacklist, then API
  Future<ThreatInfo> checkUrlSafety(String url) async {
    debugPrint('🛡️ SecurityAnalyzer: Starting safety check for URL: $url');
    
    if (!_isInitialized) {
      debugPrint('🛡️ SecurityAnalyzer: Not initialized, initializing...');
      await initialize();
    }

    try {
      // First check if URL is whitelisted - if so, return safe immediately
      debugPrint('🛡️ SecurityAnalyzer: Checking whitelist...');
      final isWhitelisted = await BubbleSettingsService.instance.isWhitelisted(url);
      if (isWhitelisted) {
        debugPrint('✅ SecurityAnalyzer: URL is whitelisted, returning safe');
        return ThreatInfo(
          url: url,
          level: ThreatLevel.safe,
          source: ThreatSource.localBlacklist,
          description: 'URL is whitelisted by user',
          confidence: 1.0, // Maximum confidence for user whitelist
          timestamp: DateTime.now(),
        );
      }

      // Check cache for non-whitelisted URLs
      debugPrint('🛡️ SecurityAnalyzer: Checking cache...');
      final cachedResult = await _threatCache!.getThreatInfo(url);
      if (cachedResult != null) {
        debugPrint('✅ SecurityAnalyzer: Found cached result: ${cachedResult.level}');
        return cachedResult;
      }

      // Check local blacklist first (faster)
      debugPrint('🛡️ SecurityAnalyzer: Checking local blacklist...');
      final localResult = await _localBlacklist!.checkUrl(url);
      if (localResult.level != ThreatLevel.safe) {
        debugPrint('⚠️ SecurityAnalyzer: Found in local blacklist: ${localResult.level}');
        final threatInfo = ThreatInfo(
          url: url,
          level: localResult.level,
          source: ThreatSource.localBlacklist,
          description: localResult.description,
          confidence: 0.95, // High confidence for local blacklist
          timestamp: DateTime.now(),
        );
        
        // Cache the result
        await _threatCache!.storeThreatInfo(threatInfo);
        return threatInfo;
      }

      // ========================= API ===================
      debugPrint('🛡️ SecurityAnalyzer: Local blacklist check passed, calling API...');
      final apiResult = await _safeBrowsingClient!.checkUrl(url);
      debugPrint('🛡️ SecurityAnalyzer: API returned: ${apiResult.threatLevel}');
      
      final threatInfo = ThreatInfo(
        url: url,
        level: apiResult.threatLevel,
        source: ThreatSource.safeBrowsingApi,
        description: apiResult.description,
        confidence: apiResult.confidence,
        timestamp: DateTime.now(),
      );

      debugPrint('🛡️ SecurityAnalyzer: Final result: ${threatInfo.level}');

      // Cache the result
      await _threatCache!.storeThreatInfo(threatInfo);
      return threatInfo;

    } catch (e) {
      debugPrint('Error checking URL safety: $e');
      // Return safe result on error to avoid blocking user
      return ThreatInfo(
        url: url,
        level: ThreatLevel.safe,
        source: ThreatSource.localBlacklist,
        description: 'Unable to verify - assumed safe',
        confidence: 0.1,
        timestamp: DateTime.now(),
      );
    }
  }

  /// Get cache statistics
  Future<Map<String, dynamic>> getCacheStatistics() async {
    if (!_isInitialized) await initialize();
    return await _threatCache!.getStatistics();
  }

  /// Clear threat cache
  Future<void> clearCache() async {
    if (!_isInitialized) await initialize();
    await _threatCache!.clearCache();
  }

  /// Update local blacklist from server
  Future<bool> updateBlacklist() async {
    if (!_isInitialized) await initialize();
    return await _localBlacklist!.updateFromServer();
  }

  /// Get blacklist statistics
  Future<Map<String, dynamic>> getBlacklistStatistics() async {
    if (!_isInitialized) await initialize();
    return await _localBlacklist!.getStatistics();
  }

  /// Dispose resources
  void dispose() {
    _safeBrowsingClient?.dispose();
  }
}

/// Threat information model with level and source
class ThreatInfo {
  final String url;
  final ThreatLevel level;
  final ThreatSource source;
  final String description;
  final double confidence;
  final DateTime timestamp;
  // Extra fields from API
  final int? apiResult;
  final String? typeDomain;
  final List<String> notes;

  const ThreatInfo({
    required this.url,
    required this.level,
    required this.source,
    required this.description,
    required this.confidence,
    required this.timestamp,
    this.apiResult,
    this.typeDomain,
    this.notes = const [],
  });

  bool get isSafe => level == ThreatLevel.safe;
  bool get isWarning => level == ThreatLevel.warning;
  bool get isDangerous => level == ThreatLevel.dangerous;

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'url': url,
      'level': level.name,
      'source': source.name,
      'description': description,
      'confidence': confidence,
      'timestamp': timestamp.toIso8601String(),
      'apiResult': apiResult,
      'typeDomain': typeDomain,
      'notes': notes,
    };
  }

  /// Create from JSON
  factory ThreatInfo.fromJson(Map<String, dynamic> json) {
    return ThreatInfo(
      url: json['url'] as String,
      level: ThreatLevel.values.firstWhere(
        (l) => l.name == json['level'],
        orElse: () => ThreatLevel.safe,
      ),
      source: ThreatSource.values.firstWhere(
        (s) => s.name == json['source'],
        orElse: () => ThreatSource.localBlacklist,
      ),
      description: json['description'] as String,
      confidence: (json['confidence'] as num).toDouble(),
      timestamp: DateTime.parse(json['timestamp'] as String),
      apiResult: json['apiResult'] as int?,
      typeDomain: json['typeDomain'] as String?,
      notes: (json['notes'] as List<dynamic>?)?.cast<String>() ?? [],
    );
  }
}

/// Threat source enumeration
enum ThreatSource {
  localBlacklist,
  safeBrowsingApi,
}

/// Local blacklist management
class LocalBlacklist {
  static const String _blacklistKey = 'security_blacklist';
  static const String _lastUpdateKey = 'blacklist_last_update';
  
  SharedPreferences? _prefs;
  final Set<String> _blacklistedDomains = {};
  final Set<String> _blacklistedUrls = {};
  final Map<String, String> _domainDescriptions = {};
  DateTime? _lastUpdate;

  /// Initialize local blacklist
  Future<void> initialize() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      await _loadBlacklist();
    } catch (e) {
      debugPrint('Failed to initialize LocalBlacklist: $e');
    }
  }

  /// Check URL against local blacklist
  Future<BlacklistResult> checkUrl(String url) async {
    try {
      final uri = Uri.parse(url);
      final domain = uri.host.toLowerCase();

      // Check exact URL match
      if (_blacklistedUrls.contains(url.toLowerCase())) {
        return BlacklistResult(
          level: ThreatLevel.dangerous,
          description: 'URL found in local blacklist',
        );
      }

      // Check domain match
      if (_blacklistedDomains.contains(domain)) {
        final description = _domainDescriptions[domain] ?? 'Domain found in local blacklist';
        return BlacklistResult(
          level: ThreatLevel.dangerous,
          description: description,
        );
      }

      // Check subdomain matches
      final domainParts = domain.split('.');
      for (int i = 1; i < domainParts.length; i++) {
        final parentDomain = domainParts.sublist(i).join('.');
        if (_blacklistedDomains.contains(parentDomain)) {
          final description = _domainDescriptions[parentDomain] ?? 'Parent domain found in local blacklist';
          return BlacklistResult(
            level: ThreatLevel.warning,
            description: description,
          );
        }
      }

      return BlacklistResult(
        level: ThreatLevel.safe,
        description: 'URL not found in local blacklist',
      );
    } catch (e) {
      debugPrint('Error checking URL in blacklist: $e');
      return BlacklistResult(
        level: ThreatLevel.safe,
        description: 'Error checking blacklist - assumed safe',
      );
    }
  }

  /// Update blacklist from server
  Future<bool> updateFromServer() async {
    try {
      // TODO: Replace with actual server endpoint
      const serverUrl = 'https://api.example.com/blacklist';
      
      final response = await http.get(
        Uri.parse(serverUrl),
        headers: {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        await _updateBlacklistData(data);
        return true;
      } else {
        debugPrint('Failed to update blacklist: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      debugPrint('Error updating blacklist: $e');
      return false;
    }
  }

  /// Load blacklist from local storage
  Future<void> _loadBlacklist() async {
    try {
      final blacklistData = _prefs?.getString(_blacklistKey);
      final lastUpdateStr = _prefs?.getString(_lastUpdateKey);
      
      if (blacklistData != null) {
        final data = json.decode(blacklistData) as Map<String, dynamic>;
        _parseBlacklistData(data);
      } else {
        // Load default blacklist
        await _loadDefaultBlacklist();
      }

      if (lastUpdateStr != null) {
        _lastUpdate = DateTime.parse(lastUpdateStr);
      }
    } catch (e) {
      debugPrint('Error loading blacklist: $e');
      await _loadDefaultBlacklist();
    }
  }

  /// Parse blacklist data from JSON
  void _parseBlacklistData(Map<String, dynamic> data) {
    _blacklistedDomains.clear();
    _blacklistedUrls.clear();
    _domainDescriptions.clear();

    // Parse domains
    final domains = data['domains'] as List<dynamic>? ?? [];
    for (final domain in domains) {
      if (domain is String) {
        _blacklistedDomains.add(domain.toLowerCase());
      } else if (domain is Map<String, dynamic>) {
        final domainName = domain['domain'] as String?;
        final description = domain['description'] as String?;
        if (domainName != null) {
          _blacklistedDomains.add(domainName.toLowerCase());
          if (description != null) {
            _domainDescriptions[domainName.toLowerCase()] = description;
          }
        }
      }
    }

    // Parse URLs
    final urls = data['urls'] as List<dynamic>? ?? [];
    for (final url in urls) {
      if (url is String) {
        _blacklistedUrls.add(url.toLowerCase());
      }
    }
  }

  /// Update blacklist data and save to storage
  Future<void> _updateBlacklistData(Map<String, dynamic> data) async {
    _parseBlacklistData(data);
    
    // Save to local storage
    await _prefs?.setString(_blacklistKey, json.encode(data));
    await _prefs?.setString(_lastUpdateKey, DateTime.now().toIso8601String());
    _lastUpdate = DateTime.now();
  }

  /// Load default blacklist for initial setup
  Future<void> _loadDefaultBlacklist() async {
    final defaultData = {
      'domains': [
        {
          'domain': 'clubvegaming.com',
          'description': 'Known phishing site targeting gaming users'
        },
        {
          'domain': 'fake-paypal.com',
          'description': 'PayPal phishing site'
        },
        {
          'domain': 'malicious-download.tk',
          'description': 'Malware distribution site'
        }
      ],
      'urls': [
        'http://suspicious-link.com/phishing',
        'https://fake-bank.net/login'
      ]
    };

    await _updateBlacklistData(defaultData);
  }

  /// Get blacklist statistics
  Future<Map<String, dynamic>> getStatistics() async {
    return {
      'domains': _blacklistedDomains.length,
      'urls': _blacklistedUrls.length,
      'lastUpdate': _lastUpdate?.toIso8601String(),
      'totalEntries': _blacklistedDomains.length + _blacklistedUrls.length,
    };
  }
}

/// Blacklist check result
class BlacklistResult {
  final ThreatLevel level;
  final String description;

  const BlacklistResult({
    required this.level,
    required this.description,
  });
}

/// Threat cache for storing analysis results
class ThreatCache {
  static const String _cacheKey = 'threat_cache';
  static const Duration _defaultTtl = Duration(hours: 24);
  
  SharedPreferences? _prefs;
  final Map<String, CachedThreatInfo> _cache = {};

  /// Initialize threat cache
  Future<void> initialize() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      await _loadCache();
    } catch (e) {
      debugPrint('Failed to initialize ThreatCache: $e');
    }
  }

  /// Get cached threat info
  Future<ThreatInfo?> getThreatInfo(String url) async {
    final cached = _cache[url];
    if (cached == null) return null;

    // Check if expired
    if (DateTime.now().isAfter(cached.expiresAt)) {
      _cache.remove(url);
      await _saveCache();
      return null;
    }

    return cached.threatInfo;
  }

  /// Store threat info in cache
  Future<void> storeThreatInfo(ThreatInfo threatInfo, {Duration? ttl}) async {
    final expiresAt = DateTime.now().add(ttl ?? _defaultTtl);
    _cache[threatInfo.url] = CachedThreatInfo(
      threatInfo: threatInfo,
      expiresAt: expiresAt,
    );
    await _saveCache();
  }

  /// Clear cache
  Future<void> clearCache() async {
    _cache.clear();
    await _saveCache();
  }

  /// Get cache statistics
  Future<Map<String, dynamic>> getStatistics() async {
    final now = DateTime.now();
    int expiredCount = 0;
    
    for (final cached in _cache.values) {
      if (now.isAfter(cached.expiresAt)) {
        expiredCount++;
      }
    }

    return {
      'totalEntries': _cache.length,
      'expiredEntries': expiredCount,
      'activeEntries': _cache.length - expiredCount,
    };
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
            _cache[entry.key] = CachedThreatInfo.fromJson(entry.value as Map<String, dynamic>);
          } catch (e) {
            debugPrint('Error parsing cached threat info: $e');
          }
        }
      }
    } catch (e) {
      debugPrint('Error loading threat cache: $e');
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
      debugPrint('Error saving threat cache: $e');
    }
  }
}

/// Cached threat information with expiration
class CachedThreatInfo {
  final ThreatInfo threatInfo;
  final DateTime expiresAt;

  const CachedThreatInfo({
    required this.threatInfo,
    required this.expiresAt,
  });

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'threatInfo': threatInfo.toJson(),
      'expiresAt': expiresAt.toIso8601String(),
    };
  }

  /// Create from JSON
  factory CachedThreatInfo.fromJson(Map<String, dynamic> json) {
    return CachedThreatInfo(
      threatInfo: ThreatInfo.fromJson(json['threatInfo'] as Map<String, dynamic>),
      expiresAt: DateTime.parse(json['expiresAt'] as String),
    );
  }
}