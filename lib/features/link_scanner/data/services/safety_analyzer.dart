import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../models/scanned_link.dart';
import '../models/link_scanner_error.dart';
import 'scan_cache.dart';
import 'performance_manager.dart';
import 'graceful_degradation_service.dart';
import 'monitoring_service.dart';

/// Safety analyzer for URL threat detection and analysis
class SafetyAnalyzer {
  static SafetyAnalyzer? _instance;
  static SafetyAnalyzer get instance => _instance ??= SafetyAnalyzer._();
  
  SafetyAnalyzer._();

  ThreatDatabase? _threatDatabase;
  ScanCache? _scanCache;
  PerformanceManager? _performanceManager;
  GracefulDegradationService? _degradationService;
  ErrorRecoveryManager? _errorRecoveryManager;
  MonitoringService? _monitoringService;
  bool _isInitialized = false;

  /// Initialize the safety analyzer with threat database
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      // Initialize threat database
      _threatDatabase = await ThreatDatabase.load();
      
      // Initialize scan cache
      _scanCache = ScanCache.instance;
      await _scanCache!.initialize();
      
      // Initialize performance manager
      _performanceManager = PerformanceManager.instance;
      _performanceManager!.initialize();
      
      // Initialize degradation service
      _degradationService = GracefulDegradationService.instance;
      
      // Initialize error recovery manager
      _errorRecoveryManager = ErrorRecoveryManager.instance;
      
      // Initialize monitoring service
      _monitoringService = MonitoringService.instance;
      await _monitoringService!.initialize();
      
      _isInitialized = true;
    } catch (e) {
      // Handle initialization error with proper error handling
      final error = InitializationError(
        component: 'SafetyAnalyzer',
        message: e.toString(),
      );
      
      _errorRecoveryManager?.recordError(error);
      
      // Try to continue with minimal functionality
      _threatDatabase = ThreatDatabase.empty();
      _scanCache = ScanCache.instance;
      await _scanCache!.initialize();
      _performanceManager = PerformanceManager.instance;
      _performanceManager!.initialize();
      _degradationService = GracefulDegradationService.instance;
      _errorRecoveryManager = ErrorRecoveryManager.instance;
      _monitoringService = MonitoringService.instance;
      await _monitoringService!.initialize();
      
      _isInitialized = true;
      
      // Handle degradation
      _degradationService!.handleError(error);
    }
  }

  /// Analyzes a URL for safety threats
  Future<ScanResult> analyzeUrl(String url) async {
    final totalStopwatch = Stopwatch()..start();
    
    try {
      // Ensure analyzer is initialized
      if (!_isInitialized) {
        await initialize();
      }

      // Check rate limiting
      if (!_performanceManager!.canProcessScan()) {
        final error = const RateLimitExceeded(currentRate: 10, maxRate: 10);
        _errorRecoveryManager?.recordError(error);
        _monitoringService?.recordError(error: error);
        
        final result = ScanResult.error(
          url: url,
          errorMessage: error.userMessage,
          scanTime: Duration.zero,
        );
        
        _monitoringService?.recordScanOperation(
          url: url,
          result: result,
          totalDuration: totalStopwatch.elapsed,
        );
        
        return result;
      }

      // Execute scan with timeout protection
      final result = await _performanceManager!.executeScanWithTimeout(
        url: url,
        scanFunction: () => _performAnalysis(url),
      );
      
      // Record successful scan operation
      _monitoringService?.recordScanOperation(
        url: url,
        result: result,
        totalDuration: totalStopwatch.elapsed,
      );
      
      return result;
    } catch (e) {
      // Convert any exception to a proper LinkScannerError
      final error = ErrorUtils.fromException(e);
      _errorRecoveryManager?.recordError(error);
      _monitoringService?.recordError(error: error);
      
      // Handle degradation if needed
      _degradationService?.handleError(error);
      
      // Attempt automatic recovery if appropriate
      if (_errorRecoveryManager?.shouldAttemptRecovery(error) == true) {
        final recoveryAction = _errorRecoveryManager?.getRecommendedRecovery(error);
        if (recoveryAction != null) {
          await _attemptRecovery(recoveryAction, url);
        }
      }
      
      final result = ScanResult.error(
        url: url,
        errorMessage: error.userMessage,
        scanTime: totalStopwatch.elapsed,
      );
      
      _monitoringService?.recordScanOperation(
        url: url,
        result: result,
        totalDuration: totalStopwatch.elapsed,
      );
      
      return result;
    }
  }

  /// Performs the actual URL analysis (internal method)
  Future<ScanResult> _performAnalysis(String url) async {
    final stopwatch = Stopwatch()..start();
    
    try {
      // Check cache first
      final cachedResult = await _scanCache!.getScanResult(url);
      if (cachedResult != null) {
        return cachedResult;
      }

      // Validate URL format
      if (!_isValidUrlFormat(url)) {
        final errorResult = ScanResult.error(
          url: url,
          errorMessage: 'Invalid URL format',
          scanTime: stopwatch.elapsed,
        );
        // Don't cache error results
        return errorResult;
      }

      final uri = Uri.parse(url);
      final domain = uri.host.toLowerCase();

      // Check threat database
      final threatInfo = await checkThreatDatabase(url);
      if (threatInfo != null) {
        final result = ScanResult.success(
          url: url,
          status: threatInfo.status,
          threats: threatInfo.threats,
          confidence: threatInfo.confidence,
          scanTime: stopwatch.elapsed,
        );
        
        // Cache threat database results for longer (they're more reliable)
        await _scanCache!.storeScanResult(result, ttl: const Duration(days: 7));
        return result;
      }

      // Analyze domain reputation
      final domainRisk = await analyzeDomain(domain);
      
      // Analyze URL patterns
      final patternRisk = await analyzeUrlPattern(url);

      // Combine analysis results
      final combinedResult = _combineAnalysisResults(
        url: url,
        domainRisk: domainRisk,
        patternRisk: patternRisk,
      );

      final result = ScanResult.success(
        url: url,
        status: combinedResult.status,
        threats: combinedResult.threats,
        confidence: combinedResult.confidence,
        scanTime: stopwatch.elapsed,
      );

      // Cache analysis results with shorter TTL (they may change)
      Duration cacheTTL;
      if (result.status == SafetyStatus.dangerous) {
        cacheTTL = const Duration(days: 3); // Cache dangerous results longer
      } else if (result.status == SafetyStatus.warning) {
        cacheTTL = const Duration(days: 1); // Cache warnings for shorter time
      } else {
        cacheTTL = const Duration(hours: 12); // Cache safe results for shorter time
      }
      
      await _scanCache!.storeScanResult(result, ttl: cacheTTL);
      return result;

    } catch (e) {
      if (e is ScanTimeoutException) {
        final timeoutError = ScanTimeout(url: url, timeout: e.timeout);
        _errorRecoveryManager?.recordError(timeoutError);
        
        return ScanResult.error(
          url: url,
          errorMessage: timeoutError.userMessage,
          scanTime: e.timeout,
        );
      }
      
      final error = ErrorUtils.fromException(e);
      _errorRecoveryManager?.recordError(error);
      
      return ScanResult.error(
        url: url,
        errorMessage: error.userMessage,
        scanTime: stopwatch.elapsed,
      );
    }
  }

  /// Checks the local threat database for known threats
  Future<ThreatInfo?> checkThreatDatabase(String url) async {
    if (_threatDatabase == null) return null;

    final uri = Uri.parse(url);
    final domain = uri.host.toLowerCase();

    // Check exact domain match
    final domainThreat = _threatDatabase!.getDomainThreat(domain);
    if (domainThreat != null) {
      return domainThreat;
    }

    // Check subdomain matches
    final subdomainThreat = _threatDatabase!.getSubdomainThreat(domain);
    if (subdomainThreat != null) {
      return subdomainThreat;
    }

    // Check URL patterns
    final patternThreat = _threatDatabase!.getPatternThreat(url);
    if (patternThreat != null) {
      return patternThreat;
    }

    return null;
  }

  /// Analyzes domain reputation and characteristics
  Future<DomainRisk> analyzeDomain(String domain) async {
    final threats = <ThreatType>[];
    double riskScore = 0.0;

    // Check TLD reputation
    final tld = _extractTLD(domain);
    final tldRisk = _threatDatabase?.getTLDRisk(tld);
    if (tldRisk != null) {
      riskScore += tldRisk.riskScore;
      if (tldRisk.isHighRisk) {
        threats.add(ThreatType.suspiciousDomain);
      }
    }

    // Check domain characteristics
    if (_isIPAddress(domain)) {
      riskScore += 0.3;
      threats.add(ThreatType.suspiciousDomain);
    }

    if (_hasSuspiciousLength(domain)) {
      riskScore += 0.2;
      threats.add(ThreatType.suspiciousDomain);
    }

    if (_hasSuspiciousCharacters(domain)) {
      riskScore += 0.25;
      threats.add(ThreatType.suspiciousDomain);
    }

    // Determine safety status
    SafetyStatus status;
    if (riskScore >= 0.7) {
      status = SafetyStatus.dangerous;
    } else if (riskScore >= 0.4) {
      status = SafetyStatus.warning;
    } else {
      status = SafetyStatus.safe;
    }

    return DomainRisk(
      domain: domain,
      status: status,
      threats: threats,
      confidence: (riskScore * 100).clamp(0, 100) / 100,
      riskScore: riskScore,
    );
  }

  /// Analyzes URL patterns for suspicious content
  Future<PatternRisk> analyzeUrlPattern(String url) async {
    final threats = <ThreatType>[];
    double riskScore = 0.0;

    // Check for suspicious keywords
    final suspiciousKeywords = [
      'free-money', 'win-prize', 'click-here', 'urgent', 'limited-time',
      'congratulations', 'winner', 'claim-now', 'verify-account',
      'update-payment', 'suspended-account', 'security-alert'
    ];

    final lowerUrl = url.toLowerCase();
    for (final keyword in suspiciousKeywords) {
      if (lowerUrl.contains(keyword)) {
        riskScore += 0.15;
        threats.add(ThreatType.suspiciousDomain);
      }
    }

    // Check for phishing patterns
    final phishingPatterns = [
      RegExp(r'paypal.*verify', caseSensitive: false),
      RegExp(r'amazon.*security', caseSensitive: false),
      RegExp(r'google.*account.*suspended', caseSensitive: false),
      RegExp(r'microsoft.*login.*required', caseSensitive: false),
    ];

    for (final pattern in phishingPatterns) {
      if (pattern.hasMatch(url)) {
        riskScore += 0.4;
        threats.add(ThreatType.phishing);
      }
    }

    // Check for URL shorteners (potential risk)
    final shortenerPatterns = [
      'bit.ly', 'tinyurl.com', 't.co', 'goo.gl', 'short.link'
    ];

    for (final shortener in shortenerPatterns) {
      if (lowerUrl.contains(shortener)) {
        riskScore += 0.2;
        threats.add(ThreatType.suspiciousDomain);
      }
    }

    // Check for excessive redirects or suspicious parameters
    if (_hasExcessiveParameters(url)) {
      riskScore += 0.1;
      threats.add(ThreatType.suspiciousDomain);
    }

    // Determine safety status
    SafetyStatus status;
    if (riskScore >= 0.6) {
      status = SafetyStatus.dangerous;
    } else if (riskScore >= 0.3) {
      status = SafetyStatus.warning;
    } else {
      status = SafetyStatus.safe;
    }

    return PatternRisk(
      url: url,
      status: status,
      threats: threats,
      confidence: (riskScore * 100).clamp(0, 100) / 100,
      riskScore: riskScore,
    );
  }

  /// Combines domain and pattern analysis results
  AnalysisResult _combineAnalysisResults({
    required String url,
    required DomainRisk domainRisk,
    required PatternRisk patternRisk,
  }) {
    // Combine threats from both analyses
    final allThreats = <ThreatType>{
      ...domainRisk.threats,
      ...patternRisk.threats,
    }.toList();

    // Calculate combined risk score (weighted average)
    final combinedRiskScore = (domainRisk.riskScore * 0.6) + 
                             (patternRisk.riskScore * 0.4);

    // Determine final safety status (take the most severe)
    SafetyStatus finalStatus;
    if (domainRisk.status == SafetyStatus.dangerous || 
        patternRisk.status == SafetyStatus.dangerous) {
      finalStatus = SafetyStatus.dangerous;
    } else if (domainRisk.status == SafetyStatus.warning || 
               patternRisk.status == SafetyStatus.warning) {
      finalStatus = SafetyStatus.warning;
    } else {
      finalStatus = SafetyStatus.safe;
    }

    // Calculate confidence based on the number of indicators
    final confidence = _calculateConfidence(
      domainRisk.confidence,
      patternRisk.confidence,
      allThreats.length,
    );

    return AnalysisResult(
      status: finalStatus,
      threats: allThreats,
      confidence: confidence,
      riskScore: combinedRiskScore,
    );
  }

  /// Calculates confidence score based on multiple factors
  double _calculateConfidence(
    double domainConfidence,
    double patternConfidence,
    int threatCount,
  ) {
    // Base confidence from individual analyses
    final baseConfidence = (domainConfidence + patternConfidence) / 2;
    
    // Boost confidence with more threat indicators
    final threatBoost = (threatCount * 0.1).clamp(0.0, 0.3);
    
    return (baseConfidence + threatBoost).clamp(0.0, 1.0);
  }

  /// Validates URL format
  bool _isValidUrlFormat(String url) {
    try {
      final uri = Uri.parse(url);
      return uri.hasScheme && 
             ['http', 'https'].contains(uri.scheme.toLowerCase()) &&
             uri.host.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  /// Extracts top-level domain from a domain string
  String _extractTLD(String domain) {
    final parts = domain.split('.');
    return parts.isNotEmpty ? '.${parts.last}' : '';
  }

  /// Checks if domain is an IP address
  bool _isIPAddress(String domain) {
    final ipPattern = RegExp(r'^\d+\.\d+\.\d+\.\d+$');
    return ipPattern.hasMatch(domain);
  }

  /// Checks if domain has suspicious length characteristics
  bool _hasSuspiciousLength(String domain) {
    // Very short domains (less than 4 chars) or very long (more than 50 chars)
    return domain.length < 4 || domain.length > 50;
  }

  /// Checks if domain contains suspicious characters
  bool _hasSuspiciousCharacters(String domain) {
    // Multiple consecutive hyphens or numbers
    return RegExp(r'--+|\d{3,}').hasMatch(domain);
  }

  /// Checks if URL has excessive parameters (potential tracking/malicious)
  bool _hasExcessiveParameters(String url) {
    try {
      final uri = Uri.parse(url);
      return uri.queryParameters.length > 10;
    } catch (e) {
      return false;
    }
  }

  /// Gets cache statistics
  Future<Map<String, dynamic>> getCacheStatistics() async {
    if (!_isInitialized) await initialize();
    
    final stats = await _scanCache!.getStatistics();
    return stats.toJson();
  }

  /// Clears the scan cache
  Future<void> clearCache() async {
    if (!_isInitialized) await initialize();
    
    await _scanCache!.clearCache();
  }

  /// Performs cache cleanup (removes expired entries)
  Future<void> cleanupCache() async {
    if (!_isInitialized) await initialize();
    
    await _scanCache!.cleanupExpiredEntries();
  }

  /// Checks if a URL has a cached result
  Future<bool> hasCachedResult(String url) async {
    if (!_isInitialized) await initialize();
    
    return await _scanCache!.hasCachedResult(url);
  }

  /// Gets the age of a cached result
  Future<Duration?> getCacheAge(String url) async {
    if (!_isInitialized) await initialize();
    
    return _scanCache!.getCacheAge(url);
  }

  /// Preloads cache with safe domains
  Future<void> preloadSafeDomains() async {
    if (!_isInitialized) await initialize();
    
    await _scanCache!.preloadSafeDomains();
  }

  /// Gets performance metrics from the performance manager
  PerformanceMetrics getPerformanceMetrics() {
    if (!_isInitialized || _performanceManager == null) {
      return const PerformanceMetrics(
        totalScansRequested: 0,
        scansRateLimited: 0,
        scansTimedOut: 0,
        overlaysCreated: 0,
        overlaysCleanedUp: 0,
        activeOverlays: 0,
        activeScanTimeouts: 0,
        rateLimitUtilization: 0.0,
      );
    }
    
    return _performanceManager!.getMetrics();
  }

  /// Resets performance metrics
  void resetPerformanceMetrics() {
    _performanceManager?.resetMetrics();
  }

  /// Gets error recovery statistics
  Map<String, dynamic> getErrorStatistics() {
    return _errorRecoveryManager?.getErrorStatistics() ?? {};
  }

  /// Gets current degradation status
  DegradationStatus? getDegradationStatus() {
    return _degradationService?.getStatus();
  }

  /// Attempts to recover from degraded state
  Future<bool> attemptRecovery() async {
    return await _degradationService?.attemptRecovery() ?? false;
  }

  /// Gets system health status
  SystemHealthStatus? getSystemHealth() {
    return _monitoringService?.getSystemHealth();
  }

  /// Gets monitoring statistics
  MonitoringStatistics? getMonitoringStatistics() {
    return _monitoringService?.getMonitoringStatistics();
  }

  /// Exports monitoring data
  Map<String, dynamic>? exportMonitoringData() {
    return _monitoringService?.exportMonitoringData();
  }

  /// Disposes of resources
  void dispose() {
    _performanceManager?.dispose();
  }

  /// Attempts automatic recovery based on the recovery action
  Future<void> _attemptRecovery(RecoveryAction action, String url) async {
    try {
      switch (action) {
        case RecoveryAction.retryOperation:
          // Retry will be handled by the caller
          break;
        case RecoveryAction.waitAndRetry:
          await Future.delayed(const Duration(seconds: 1));
          break;
        case RecoveryAction.useOfflineMode:
          _degradationService?.enableOfflineMode();
          break;
        case RecoveryAction.clearCache:
          await _scanCache?.clearCache();
          break;
        case RecoveryAction.skipUrl:
          // Skip will be handled by the caller
          break;
        default:
          // Other recovery actions require user intervention
          break;
      }
    } catch (e) {
      // Recovery failed, but don't throw - just log
      final recoveryError = UnknownError(
        message: 'Recovery action failed: ${action.name}',
        originalError: e,
      );
      _errorRecoveryManager?.recordError(recoveryError);
    }
  }
}

/// Threat information from database
class ThreatInfo {
  final SafetyStatus status;
  final List<ThreatType> threats;
  final double confidence;
  final DateTime lastUpdated;
  final String? description;

  const ThreatInfo({
    required this.status,
    required this.threats,
    required this.confidence,
    required this.lastUpdated,
    this.description,
  });

  factory ThreatInfo.fromJson(Map<String, dynamic> json) {
    return ThreatInfo(
      status: SafetyStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => SafetyStatus.unknown,
      ),
      threats: (json['threats'] as List<dynamic>?)
              ?.map((t) => ThreatType.values.firstWhere(
                    (threat) => threat.name == t,
                    orElse: () => ThreatType.suspiciousDomain,
                  ))
              .toList() ??
          [],
      confidence: (json['confidence'] as num).toDouble(),
      lastUpdated: DateTime.parse(json['lastUpdated'] as String),
      description: json['description'] as String?,
    );
  }
}

/// Domain risk analysis result
class DomainRisk {
  final String domain;
  final SafetyStatus status;
  final List<ThreatType> threats;
  final double confidence;
  final double riskScore;

  const DomainRisk({
    required this.domain,
    required this.status,
    required this.threats,
    required this.confidence,
    required this.riskScore,
  });
}

/// URL pattern risk analysis result
class PatternRisk {
  final String url;
  final SafetyStatus status;
  final List<ThreatType> threats;
  final double confidence;
  final double riskScore;

  const PatternRisk({
    required this.url,
    required this.status,
    required this.threats,
    required this.confidence,
    required this.riskScore,
  });
}

/// Combined analysis result
class AnalysisResult {
  final SafetyStatus status;
  final List<ThreatType> threats;
  final double confidence;
  final double riskScore;

  const AnalysisResult({
    required this.status,
    required this.threats,
    required this.confidence,
    required this.riskScore,
  });
}

/// TLD risk information
class TLDRisk {
  final String tld;
  final double riskScore;
  final String reason;

  const TLDRisk({
    required this.tld,
    required this.riskScore,
    required this.reason,
  });

  bool get isHighRisk => riskScore >= 0.5;

  factory TLDRisk.fromJson(Map<String, dynamic> json) {
    return TLDRisk(
      tld: json['tld'] as String,
      riskScore: (json['riskScore'] as num?)?.toDouble() ?? 
                 ((json['risk'] == 'high') ? 0.7 : (json['risk'] == 'medium') ? 0.5 : 0.3),
      reason: json['reason'] as String,
    );
  }
}

/// Threat database for local threat information storage
class ThreatDatabase {
  final Map<String, ThreatInfo> _domains;
  final Map<String, ThreatInfo> _patterns;
  final Map<String, TLDRisk> _tlds;

  ThreatDatabase._({
    required Map<String, ThreatInfo> domains,
    required Map<String, ThreatInfo> patterns,
    required Map<String, TLDRisk> tlds,
  }) : _domains = domains,
       _patterns = patterns,
       _tlds = tlds;

  /// Creates an empty threat database
  factory ThreatDatabase.empty() {
    return ThreatDatabase._(
      domains: {},
      patterns: {},
      tlds: {},
    );
  }

  /// Creates threat database from JSON data
  factory ThreatDatabase._fromJson(Map<String, dynamic> json) {
    final domains = <String, ThreatInfo>{};
    final patterns = <String, ThreatInfo>{};
    final tlds = <String, TLDRisk>{};

    // Parse domains
    final domainsData = json['domains'] as Map<String, dynamic>? ?? {};
    for (final entry in domainsData.entries) {
      try {
        domains[entry.key] = ThreatInfo.fromJson(entry.value as Map<String, dynamic>);
      } catch (e) {
        debugPrint('Error parsing domain ${entry.key}: $e');
      }
    }

    // Parse patterns
    final patternsData = json['patterns'] as Map<String, dynamic>? ?? {};
    for (final entry in patternsData.entries) {
      try {
        patterns[entry.key] = ThreatInfo.fromJson(entry.value as Map<String, dynamic>);
      } catch (e) {
        debugPrint('Error parsing pattern ${entry.key}: $e');
      }
    }

    // Parse TLDs
    final tldsData = json['tlds'] as Map<String, dynamic>? ?? {};
    for (final entry in tldsData.entries) {
      try {
        tlds[entry.key] = TLDRisk.fromJson({
          'tld': entry.key,
          ...entry.value as Map<String, dynamic>,
        });
      } catch (e) {
        debugPrint('Error parsing TLD ${entry.key}: $e');
      }
    }

    return ThreatDatabase._(
      domains: domains,
      patterns: patterns,
      tlds: tlds,
    );
  }

  /// Loads threat database from assets
  static Future<ThreatDatabase> load() async {
    try {
      final jsonString = await rootBundle.loadString('assets/threat_database.json');
      final jsonData = json.decode(jsonString) as Map<String, dynamic>;
      
      return ThreatDatabase._fromJson(jsonData);
    } catch (e) {
      debugPrint('Failed to load threat database: $e');
      return ThreatDatabase._createMockDatabase();
    }
  }

  /// Creates a mock database for testing (will be replaced in subtask 3.2)
  static ThreatDatabase _createMockDatabase() {
    final domains = <String, ThreatInfo>{
      'clubvegaming.com': ThreatInfo(
        status: SafetyStatus.dangerous,
        threats: [ThreatType.phishing, ThreatType.scam],
        confidence: 0.95,
        lastUpdated: DateTime.now(),
        description: 'Known phishing site targeting gaming users',
      ),
    };

    final patterns = <String, ThreatInfo>{};

    final tlds = <String, TLDRisk>{
      '.tk': TLDRisk(
        tld: '.tk',
        riskScore: 0.7,
        reason: 'commonly_abused',
      ),
      '.ml': TLDRisk(
        tld: '.ml',
        riskScore: 0.7,
        reason: 'commonly_abused',
      ),
    };

    return ThreatDatabase._(
      domains: domains,
      patterns: patterns,
      tlds: tlds,
    );
  }

  /// Gets threat information for a specific domain
  ThreatInfo? getDomainThreat(String domain) {
    return _domains[domain.toLowerCase()];
  }

  /// Gets threat information for subdomains
  ThreatInfo? getSubdomainThreat(String domain) {
    final parts = domain.split('.');
    if (parts.length < 2) return null;

    // Check parent domains
    for (int i = 1; i < parts.length; i++) {
      final parentDomain = parts.sublist(i).join('.');
      final threat = _domains[parentDomain];
      if (threat != null) {
        return threat;
      }
    }

    return null;
  }

  /// Gets threat information based on URL patterns
  ThreatInfo? getPatternThreat(String url) {
    for (final entry in _patterns.entries) {
      final pattern = entry.key;
      final threat = entry.value;
      
      if (RegExp(pattern, caseSensitive: false).hasMatch(url)) {
        return threat;
      }
    }
    return null;
  }

  /// Gets TLD risk information
  TLDRisk? getTLDRisk(String tld) {
    return _tlds[tld.toLowerCase()];
  }

  /// Gets the number of known threats
  int get threatCount => _domains.length + _patterns.length;

  /// Gets all known dangerous domains
  List<String> get dangerousDomains {
    return _domains.entries
        .where((entry) => entry.value.status == SafetyStatus.dangerous)
        .map((entry) => entry.key)
        .toList();
  }

  /// Checks if a domain is a known URL shortener
  bool isUrlShortener(String domain) {
    // This could be expanded to load from JSON in the future
    final shorteners = [
      'bit.ly', 'tinyurl.com', 't.co', 'goo.gl', 'short.link',
      'ow.ly', 'buff.ly', 'is.gd', 'tiny.cc', 'rebrand.ly'
    ];
    return shorteners.contains(domain.toLowerCase());
  }

  /// Gets URL shortener risk information
  double getUrlShortenerRisk(String domain) {
    // Basic risk assessment for URL shorteners
    final trustedShorteners = ['t.co', 'goo.gl']; // Twitter, Google
    if (trustedShorteners.contains(domain.toLowerCase())) {
      return 0.1; // Low risk
    }
    return 0.3; // Medium risk for other shorteners
  }

  /// Checks if text contains suspicious keywords
  bool containsSuspiciousKeywords(String text) {
    final suspiciousKeywords = [
      'free-money', 'win-prize', 'click-here', 'urgent', 'limited-time',
      'congratulations', 'winner', 'claim-now', 'verify-account',
      'update-payment', 'suspended-account', 'security-alert'
    ];
    
    final lowerText = text.toLowerCase();
    return suspiciousKeywords.any((keyword) => lowerText.contains(keyword));
  }

  /// Gets database statistics
  Map<String, int> get statistics {
    return {
      'domains': _domains.length,
      'patterns': _patterns.length,
      'tlds': _tlds.length,
      'dangerousDomains': dangerousDomains.length,
    };
  }
}