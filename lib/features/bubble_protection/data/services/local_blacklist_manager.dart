import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Enhanced local blacklist manager with hash-based lookup and synchronization
class LocalBlacklistManager {
  static LocalBlacklistManager? _instance;
  static LocalBlacklistManager get instance => _instance ??= LocalBlacklistManager._();
  
  LocalBlacklistManager._();

  static const String _blacklistKey = 'enhanced_blacklist';
  static const String _hashIndexKey = 'blacklist_hash_index';
  static const String _lastUpdateKey = 'blacklist_last_update';
  static const String _versionKey = 'blacklist_version';
  
  SharedPreferences? _prefs;
  Set<String> _blacklistedDomains = {};
  Set<String> _blacklistedUrls = {};
  Map<String, String> _domainDescriptions = {};
  Map<String, String> _urlDescriptions = {};
  
  // Hash-based lookup for performance
  Map<String, String> _domainHashes = {}; // hash -> domain
  Map<String, String> _urlHashes = {}; // hash -> url
  
  DateTime? _lastUpdate;
  String? _currentVersion;
  bool _isInitialized = false;

  /// Initialize the blacklist manager
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      _prefs = await SharedPreferences.getInstance();
      await _loadBlacklist();
      await _buildHashIndex();
      _isInitialized = true;
    } catch (e) {
      debugPrint('Failed to initialize LocalBlacklistManager: $e');
      await _loadDefaultBlacklist();
      _isInitialized = true;
    }
  }

  /// Fast URL checking with hash-based lookup
  Future<BlacklistCheckResult> checkUrl(String url) async {
    if (!_isInitialized) {
      await initialize();
    }

    try {
      final normalizedUrl = _normalizeUrl(url);
      final uri = Uri.parse(normalizedUrl);
      final domain = uri.host.toLowerCase();

      // Fast hash-based exact URL check
      final urlHash = _generateHash(normalizedUrl);
      if (_urlHashes.containsKey(urlHash)) {
        final matchedUrl = _urlHashes[urlHash]!;
        return BlacklistCheckResult(
          isBlacklisted: true,
          threatLevel: ThreatLevel.dangerous,
          description: _urlDescriptions[matchedUrl] ?? 'URL found in blacklist',
          matchType: MatchType.exactUrl,
          matchedEntry: matchedUrl,
        );
      }

      // Fast hash-based domain check
      final domainHash = _generateHash(domain);
      if (_domainHashes.containsKey(domainHash)) {
        final matchedDomain = _domainHashes[domainHash]!;
        return BlacklistCheckResult(
          isBlacklisted: true,
          threatLevel: ThreatLevel.dangerous,
          description: _domainDescriptions[matchedDomain] ?? 'Domain found in blacklist',
          matchType: MatchType.exactDomain,
          matchedEntry: matchedDomain,
        );
      }

      // Check subdomain matches (slower but necessary)
      final subdomainResult = await _checkSubdomains(domain);
      if (subdomainResult.isBlacklisted) {
        return subdomainResult;
      }

      // Check URL patterns
      final patternResult = await _checkUrlPatterns(normalizedUrl);
      if (patternResult.isBlacklisted) {
        return patternResult;
      }

      return BlacklistCheckResult(
        isBlacklisted: false,
        threatLevel: ThreatLevel.safe,
        description: 'URL not found in blacklist',
        matchType: MatchType.none,
        matchedEntry: null,
      );

    } catch (e) {
      debugPrint('Error checking URL in blacklist: $e');
      return BlacklistCheckResult(
        isBlacklisted: false,
        threatLevel: ThreatLevel.safe,
        description: 'Error checking blacklist - assumed safe',
        matchType: MatchType.error,
        matchedEntry: null,
      );
    }
  }

  /// Update blacklist from server with synchronization
  Future<BlacklistUpdateResult> updateFromServer() async {
    try {
      // TODO: Replace with actual server endpoint
      const serverUrl = 'https://api.shieldnet.com/v1/blacklist';
      
      final headers = <String, String>{
        'Accept': 'application/json',
        'User-Agent': 'ShieldNet-App/1.0.0',
      };

      // Add version header for incremental updates
      if (_currentVersion != null) {
        headers['If-None-Match'] = _currentVersion!;
      }

      final response = await http.get(
        Uri.parse(serverUrl),
        headers: headers,
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 304) {
        // No updates available
        return BlacklistUpdateResult(
          success: true,
          message: 'Blacklist is up to date',
          entriesAdded: 0,
          entriesRemoved: 0,
          newVersion: _currentVersion,
        );
      }

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        final updateResult = await _processServerUpdate(data);
        
        // Update version and timestamp
        _currentVersion = response.headers['etag'] ?? data['version'] as String?;
        _lastUpdate = DateTime.now();
        
        await _saveBlacklist();
        await _buildHashIndex();
        
        return updateResult;
      } else {
        return BlacklistUpdateResult(
          success: false,
          message: 'Server returned ${response.statusCode}',
          entriesAdded: 0,
          entriesRemoved: 0,
          newVersion: _currentVersion,
        );
      }
    } catch (e) {
      debugPrint('Error updating blacklist: $e');
      return BlacklistUpdateResult(
        success: false,
        message: 'Update failed: $e',
        entriesAdded: 0,
        entriesRemoved: 0,
        newVersion: _currentVersion,
      );
    }
  }

  /// Add URL to blacklist
  Future<void> addUrl(String url, {String? description}) async {
    if (!_isInitialized) await initialize();
    
    final normalizedUrl = _normalizeUrl(url);
    _blacklistedUrls.add(normalizedUrl);
    
    if (description != null) {
      _urlDescriptions[normalizedUrl] = description;
    }
    
    await _saveBlacklist();
    await _buildHashIndex();
  }

  /// Add domain to blacklist
  Future<void> addDomain(String domain, {String? description}) async {
    if (!_isInitialized) await initialize();
    
    final normalizedDomain = domain.toLowerCase();
    _blacklistedDomains.add(normalizedDomain);
    
    if (description != null) {
      _domainDescriptions[normalizedDomain] = description;
    }
    
    await _saveBlacklist();
    await _buildHashIndex();
  }

  /// Remove URL from blacklist
  Future<void> removeUrl(String url) async {
    if (!_isInitialized) await initialize();
    
    final normalizedUrl = _normalizeUrl(url);
    _blacklistedUrls.remove(normalizedUrl);
    _urlDescriptions.remove(normalizedUrl);
    
    await _saveBlacklist();
    await _buildHashIndex();
  }

  /// Remove domain from blacklist
  Future<void> removeDomain(String domain) async {
    if (!_isInitialized) await initialize();
    
    final normalizedDomain = domain.toLowerCase();
    _blacklistedDomains.remove(normalizedDomain);
    _domainDescriptions.remove(normalizedDomain);
    
    await _saveBlacklist();
    await _buildHashIndex();
  }

  /// Get blacklist statistics
  Future<BlacklistStatistics> getStatistics() async {
    if (!_isInitialized) await initialize();
    
    return BlacklistStatistics(
      totalDomains: _blacklistedDomains.length,
      totalUrls: _blacklistedUrls.length,
      totalEntries: _blacklistedDomains.length + _blacklistedUrls.length,
      lastUpdate: _lastUpdate,
      currentVersion: _currentVersion,
      hashIndexSize: _domainHashes.length + _urlHashes.length,
    );
  }

  /// Export blacklist data
  Map<String, dynamic> exportData() {
    return {
      'domains': _blacklistedDomains.map((domain) => {
        'domain': domain,
        'description': _domainDescriptions[domain],
      }).toList(),
      'urls': _blacklistedUrls.map((url) => {
        'url': url,
        'description': _urlDescriptions[url],
      }).toList(),
      'version': _currentVersion,
      'lastUpdate': _lastUpdate?.toIso8601String(),
    };
  }

  /// Import blacklist data
  Future<void> importData(Map<String, dynamic> data) async {
    await _processBlacklistData(data);
    await _saveBlacklist();
    await _buildHashIndex();
  }

  /// Clear all blacklist data
  Future<void> clearAll() async {
    _blacklistedDomains.clear();
    _blacklistedUrls.clear();
    _domainDescriptions.clear();
    _urlDescriptions.clear();
    _domainHashes.clear();
    _urlHashes.clear();
    _currentVersion = null;
    _lastUpdate = null;
    
    await _saveBlacklist();
  }

  /// Check if blacklist needs update (older than 24 hours)
  bool needsUpdate() {
    if (_lastUpdate == null) return true;
    return DateTime.now().difference(_lastUpdate!).inHours >= 24;
  }

  /// Generate hash for fast lookup
  String _generateHash(String input) {
    final bytes = utf8.encode(input.toLowerCase());
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// Normalize URL for consistent comparison
  String _normalizeUrl(String url) {
    try {
      final uri = Uri.parse(url);
      return uri.toString().toLowerCase();
    } catch (e) {
      return url.toLowerCase();
    }
  }

  /// Build hash index for fast lookups
  Future<void> _buildHashIndex() async {
    _domainHashes.clear();
    _urlHashes.clear();

    // Build domain hash index
    for (final domain in _blacklistedDomains) {
      final hash = _generateHash(domain);
      _domainHashes[hash] = domain;
    }

    // Build URL hash index
    for (final url in _blacklistedUrls) {
      final hash = _generateHash(url);
      _urlHashes[hash] = url;
    }

    // Save hash index to storage for faster startup
    await _saveHashIndex();
  }

  /// Check subdomain matches
  Future<BlacklistCheckResult> _checkSubdomains(String domain) async {
    final domainParts = domain.split('.');
    
    for (int i = 1; i < domainParts.length; i++) {
      final parentDomain = domainParts.sublist(i).join('.');
      final parentHash = _generateHash(parentDomain);
      
      if (_domainHashes.containsKey(parentHash)) {
        final matchedDomain = _domainHashes[parentHash]!;
        return BlacklistCheckResult(
          isBlacklisted: true,
          threatLevel: ThreatLevel.warning, // Lower threat for subdomain match
          description: _domainDescriptions[matchedDomain] ?? 'Parent domain found in blacklist',
          matchType: MatchType.subdomainMatch,
          matchedEntry: matchedDomain,
        );
      }
    }

    return BlacklistCheckResult(
      isBlacklisted: false,
      threatLevel: ThreatLevel.safe,
      description: 'No subdomain matches found',
      matchType: MatchType.none,
      matchedEntry: null,
    );
  }

  /// Check URL patterns (for future pattern-based matching)
  Future<BlacklistCheckResult> _checkUrlPatterns(String url) async {
    // TODO: Implement pattern-based matching if needed
    // For now, return safe result
    return BlacklistCheckResult(
      isBlacklisted: false,
      threatLevel: ThreatLevel.safe,
      description: 'No pattern matches found',
      matchType: MatchType.none,
      matchedEntry: null,
    );
  }

  /// Load blacklist from local storage
  Future<void> _loadBlacklist() async {
    try {
      final blacklistData = _prefs?.getString(_blacklistKey);
      final lastUpdateStr = _prefs?.getString(_lastUpdateKey);
      final version = _prefs?.getString(_versionKey);
      
      if (blacklistData != null) {
        final data = json.decode(blacklistData) as Map<String, dynamic>;
        await _processBlacklistData(data);
      } else {
        await _loadDefaultBlacklist();
      }

      if (lastUpdateStr != null) {
        _lastUpdate = DateTime.parse(lastUpdateStr);
      }

      _currentVersion = version;
      
      // Load hash index if available
      await _loadHashIndex();
      
    } catch (e) {
      debugPrint('Error loading blacklist: $e');
      await _loadDefaultBlacklist();
    }
  }

  /// Process blacklist data from various sources
  Future<void> _processBlacklistData(Map<String, dynamic> data) async {
    _blacklistedDomains.clear();
    _blacklistedUrls.clear();
    _domainDescriptions.clear();
    _urlDescriptions.clear();

    // Process domains
    final domains = data['domains'] as List<dynamic>? ?? [];
    for (final domainData in domains) {
      if (domainData is String) {
        _blacklistedDomains.add(domainData.toLowerCase());
      } else if (domainData is Map<String, dynamic>) {
        final domain = domainData['domain'] as String?;
        final description = domainData['description'] as String?;
        
        if (domain != null) {
          final normalizedDomain = domain.toLowerCase();
          _blacklistedDomains.add(normalizedDomain);
          
          if (description != null) {
            _domainDescriptions[normalizedDomain] = description;
          }
        }
      }
    }

    // Process URLs
    final urls = data['urls'] as List<dynamic>? ?? [];
    for (final urlData in urls) {
      if (urlData is String) {
        final normalizedUrl = _normalizeUrl(urlData);
        _blacklistedUrls.add(normalizedUrl);
      } else if (urlData is Map<String, dynamic>) {
        final url = urlData['url'] as String?;
        final description = urlData['description'] as String?;
        
        if (url != null) {
          final normalizedUrl = _normalizeUrl(url);
          _blacklistedUrls.add(normalizedUrl);
          
          if (description != null) {
            _urlDescriptions[normalizedUrl] = description;
          }
        }
      }
    }
  }

  /// Process server update response
  Future<BlacklistUpdateResult> _processServerUpdate(Map<String, dynamic> data) async {
    final oldDomainCount = _blacklistedDomains.length;
    final oldUrlCount = _blacklistedUrls.length;

    // Handle incremental updates if supported
    final updateType = data['updateType'] as String? ?? 'full';
    
    if (updateType == 'incremental') {
      await _processIncrementalUpdate(data);
    } else {
      await _processBlacklistData(data);
    }

    final newDomainCount = _blacklistedDomains.length;
    final newUrlCount = _blacklistedUrls.length;
    
    final entriesAdded = (newDomainCount + newUrlCount) - (oldDomainCount + oldUrlCount);
    final entriesRemoved = entriesAdded < 0 ? -entriesAdded : 0;

    return BlacklistUpdateResult(
      success: true,
      message: 'Blacklist updated successfully',
      entriesAdded: entriesAdded > 0 ? entriesAdded : 0,
      entriesRemoved: entriesRemoved,
      newVersion: data['version'] as String?,
    );
  }

  /// Process incremental update
  Future<void> _processIncrementalUpdate(Map<String, dynamic> data) async {
    // Add new entries
    final additions = data['additions'] as Map<String, dynamic>? ?? {};
    if (additions.isNotEmpty) {
      await _processBlacklistData(additions);
    }

    // Remove entries
    final removals = data['removals'] as Map<String, dynamic>? ?? {};
    final domainsToRemove = removals['domains'] as List<dynamic>? ?? [];
    final urlsToRemove = removals['urls'] as List<dynamic>? ?? [];

    for (final domain in domainsToRemove) {
      if (domain is String) {
        final normalizedDomain = domain.toLowerCase();
        _blacklistedDomains.remove(normalizedDomain);
        _domainDescriptions.remove(normalizedDomain);
      }
    }

    for (final url in urlsToRemove) {
      if (url is String) {
        final normalizedUrl = _normalizeUrl(url);
        _blacklistedUrls.remove(normalizedUrl);
        _urlDescriptions.remove(normalizedUrl);
      }
    }
  }

  /// Save blacklist to local storage
  Future<void> _saveBlacklist() async {
    try {
      final data = {
        'domains': _blacklistedDomains.map((domain) => {
          'domain': domain,
          'description': _domainDescriptions[domain],
        }).toList(),
        'urls': _blacklistedUrls.map((url) => {
          'url': url,
          'description': _urlDescriptions[url],
        }).toList(),
        'version': _currentVersion,
      };

      await _prefs?.setString(_blacklistKey, json.encode(data));
      
      if (_lastUpdate != null) {
        await _prefs?.setString(_lastUpdateKey, _lastUpdate!.toIso8601String());
      }
      
      if (_currentVersion != null) {
        await _prefs?.setString(_versionKey, _currentVersion!);
      }
    } catch (e) {
      debugPrint('Error saving blacklist: $e');
    }
  }

  /// Save hash index to storage
  Future<void> _saveHashIndex() async {
    try {
      final hashData = {
        'domainHashes': _domainHashes,
        'urlHashes': _urlHashes,
      };
      await _prefs?.setString(_hashIndexKey, json.encode(hashData));
    } catch (e) {
      debugPrint('Error saving hash index: $e');
    }
  }

  /// Load hash index from storage
  Future<void> _loadHashIndex() async {
    try {
      final hashData = _prefs?.getString(_hashIndexKey);
      if (hashData != null) {
        final data = json.decode(hashData) as Map<String, dynamic>;
        _domainHashes = Map<String, String>.from(data['domainHashes'] ?? {});
        _urlHashes = Map<String, String>.from(data['urlHashes'] ?? {});
      }
    } catch (e) {
      debugPrint('Error loading hash index: $e');
      // Rebuild hash index if loading fails
      await _buildHashIndex();
    }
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
        },
        {
          'domain': 'phishing-bank.net',
          'description': 'Banking phishing site'
        },
        {
          'domain': 'scam-lottery.ml',
          'description': 'Lottery scam site'
        }
      ],
      'urls': [
        {
          'url': 'http://suspicious-link.com/phishing',
          'description': 'Phishing page'
        },
        {
          'url': 'https://fake-bank.net/login',
          'description': 'Fake banking login'
        }
      ],
      'version': '1.0.0'
    };

    await _processBlacklistData(defaultData);
    _currentVersion = defaultData['version'] as String;
    _lastUpdate = DateTime.now();
  }
}

/// Blacklist check result
class BlacklistCheckResult {
  final bool isBlacklisted;
  final ThreatLevel threatLevel;
  final String description;
  final MatchType matchType;
  final String? matchedEntry;

  const BlacklistCheckResult({
    required this.isBlacklisted,
    required this.threatLevel,
    required this.description,
    required this.matchType,
    required this.matchedEntry,
  });
}

/// Blacklist update result
class BlacklistUpdateResult {
  final bool success;
  final String message;
  final int entriesAdded;
  final int entriesRemoved;
  final String? newVersion;

  const BlacklistUpdateResult({
    required this.success,
    required this.message,
    required this.entriesAdded,
    required this.entriesRemoved,
    required this.newVersion,
  });
}

/// Blacklist statistics
class BlacklistStatistics {
  final int totalDomains;
  final int totalUrls;
  final int totalEntries;
  final DateTime? lastUpdate;
  final String? currentVersion;
  final int hashIndexSize;

  const BlacklistStatistics({
    required this.totalDomains,
    required this.totalUrls,
    required this.totalEntries,
    required this.lastUpdate,
    required this.currentVersion,
    required this.hashIndexSize,
  });

  Map<String, dynamic> toJson() {
    return {
      'totalDomains': totalDomains,
      'totalUrls': totalUrls,
      'totalEntries': totalEntries,
      'lastUpdate': lastUpdate?.toIso8601String(),
      'currentVersion': currentVersion,
      'hashIndexSize': hashIndexSize,
    };
  }
}

/// Match type enumeration
enum MatchType {
  none,
  exactUrl,
  exactDomain,
  subdomainMatch,
  patternMatch,
  error,
}

/// Threat level enumeration
enum ThreatLevel {
  safe,
  warning,
  dangerous,
}