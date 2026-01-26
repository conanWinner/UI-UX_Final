import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/scanned_link.dart';
import '../models/link_scanner_error.dart';
import '../../../../core/services/link_scanner_service.dart';
import '../services/graceful_degradation_service.dart';

/// Statistics model for tracking scan results
class ScanStatistics {
  final int totalScanned;
  final int threatsDetected;
  final int safeLinks;
  final int warningLinks;
  final int dangerousLinks;
  final DateTime lastScanTime;
  final Duration averageScanTime;

  const ScanStatistics({
    required this.totalScanned,
    required this.threatsDetected,
    required this.safeLinks,
    required this.warningLinks,
    required this.dangerousLinks,
    required this.lastScanTime,
    required this.averageScanTime,
  });

  /// Creates empty statistics
  factory ScanStatistics.empty() {
    return ScanStatistics(
      totalScanned: 0,
      threatsDetected: 0,
      safeLinks: 0,
      warningLinks: 0,
      dangerousLinks: 0,
      lastScanTime: DateTime.now(),
      averageScanTime: Duration.zero,
    );
  }

  /// Creates a copy with updated values
  ScanStatistics copyWith({
    int? totalScanned,
    int? threatsDetected,
    int? safeLinks,
    int? warningLinks,
    int? dangerousLinks,
    DateTime? lastScanTime,
    Duration? averageScanTime,
  }) {
    return ScanStatistics(
      totalScanned: totalScanned ?? this.totalScanned,
      threatsDetected: threatsDetected ?? this.threatsDetected,
      safeLinks: safeLinks ?? this.safeLinks,
      warningLinks: warningLinks ?? this.warningLinks,
      dangerousLinks: dangerousLinks ?? this.dangerousLinks,
      lastScanTime: lastScanTime ?? this.lastScanTime,
      averageScanTime: averageScanTime ?? this.averageScanTime,
    );
  }

  /// Converts to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'totalScanned': totalScanned,
      'threatsDetected': threatsDetected,
      'safeLinks': safeLinks,
      'warningLinks': warningLinks,
      'dangerousLinks': dangerousLinks,
      'lastScanTime': lastScanTime.toIso8601String(),
      'averageScanTime': averageScanTime.inMilliseconds,
    };
  }

  /// Creates from JSON
  factory ScanStatistics.fromJson(Map<String, dynamic> json) {
    return ScanStatistics(
      totalScanned: json['totalScanned'] as int? ?? 0,
      threatsDetected: json['threatsDetected'] as int? ?? 0,
      safeLinks: json['safeLinks'] as int? ?? 0,
      warningLinks: json['warningLinks'] as int? ?? 0,
      dangerousLinks: json['dangerousLinks'] as int? ?? 0,
      lastScanTime: DateTime.tryParse(json['lastScanTime'] as String? ?? '') ?? DateTime.now(),
      averageScanTime: Duration(milliseconds: json['averageScanTime'] as int? ?? 0),
    );
  }
}

/// Controller for managing Link Scanner functionality
class LinkScannerController extends ChangeNotifier {
  static const String _settingsKey = 'link_scanner_settings';
  static const String _statisticsKey = 'link_scanner_statistics';
  
  SharedPreferences? _prefs;
  ScannerSettings _settings = ScannerSettings.defaultSettings;
  ScanStatistics _statistics = ScanStatistics.empty();
  GracefulDegradationService? _degradationService;
  bool _isInitialized = false;

  /// Current scanner settings
  ScannerSettings get settings => _settings;
  
  /// Current scan statistics
  ScanStatistics get statistics => _statistics;
  
  /// Whether the controller is initialized
  bool get isInitialized => _isInitialized;

  /// Initialize the controller
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      _prefs = await SharedPreferences.getInstance();
      await _loadSettings();
      await _loadStatistics();
      
      // Initialize degradation service
      _degradationService = GracefulDegradationService.instance;
      
      _isInitialized = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to initialize LinkScannerController: $e');
      
      // Handle initialization error gracefully
      final error = InitializationError(
        component: 'LinkScannerController',
        message: e.toString(),
      );
      
      _degradationService = GracefulDegradationService.instance;
      _degradationService?.handleError(error);
      
      // Continue with default values
      _isInitialized = true;
      notifyListeners();
    }
  }

  // Service Management Methods

  /// Check if accessibility permission is granted
  Future<bool> hasAccessibilityPermission() async {
    try {
      return await LinkScannerService.hasAccessibilityPermission();
    } catch (e) {
      debugPrint('Error checking accessibility permission: $e');
      
      // Handle permission check error
      final error = ErrorUtils.fromException(e);
      _degradationService?.handleError(error);
      
      return false;
    }
  }

  /// Request accessibility permission
  Future<void> requestAccessibilityPermission() async {
    try {
      await LinkScannerService.requestAccessibilityPermission();
    } catch (e) {
      debugPrint('Error requesting accessibility permission: $e');
      
      // Handle permission request error
      final error = const AccessibilityPermissionDenied();
      _degradationService?.handleError(error);
      
      rethrow;
    }
  }

  /// Check if link scanning service is active
  Future<bool> isServiceActive() async {
    try {
      return await LinkScannerService.isLinkScanningActive();
    } catch (e) {
      debugPrint('Error checking service status: $e');
      
      // Handle service check error
      final error = const ServiceNotRunning();
      _degradationService?.handleError(error);
      
      return false;
    }
  }

  // Settings Management Methods

  /// Enable link scanning
  Future<void> enableScanning() async {
    try {
      await LinkScannerService.enableLinkScanning();
      _settings = _settings.copyWith(enabled: true);
      await _saveSettings();
      notifyListeners();
    } catch (e) {
      debugPrint('Error enabling scanning: $e');
      rethrow;
    }
  }

  /// Disable link scanning
  Future<void> disableScanning() async {
    try {
      await LinkScannerService.disableLinkScanning();
      _settings = _settings.copyWith(enabled: false);
      await _saveSettings();
      notifyListeners();
    } catch (e) {
      debugPrint('Error disabling scanning: $e');
      rethrow;
    }
  }

  /// Set warning level
  Future<void> setWarningLevel(WarningLevel level) async {
    try {
      _settings = _settings.copyWith(warningLevel: level);
      await _saveSettings();
      
      // Apply settings to native service if enabled
      if (_settings.enabled) {
        await _applySettingsToService();
      }
      
      notifyListeners();
    } catch (e) {
      debugPrint('Error setting warning level: $e');
      rethrow;
    }
  }

  /// Get current warning level
  WarningLevel getWarningLevel() {
    return _settings.warningLevel;
  }

  /// Update scanner settings
  Future<void> updateSettings(ScannerSettings newSettings) async {
    try {
      _settings = newSettings;
      await _saveSettings();
      
      // Apply settings to native service
      if (_settings.enabled) {
        await _applySettingsToService();
      }
      
      notifyListeners();
    } catch (e) {
      debugPrint('Error updating settings: $e');
      rethrow;
    }
  }

  /// Toggle notifications
  Future<void> toggleNotifications(bool enabled) async {
    try {
      _settings = _settings.copyWith(showNotifications: enabled);
      await _saveSettings();
      notifyListeners();
    } catch (e) {
      debugPrint('Error toggling notifications: $e');
      rethrow;
    }
  }

  /// Toggle overlay warnings
  Future<void> toggleOverlay(bool enabled) async {
    try {
      _settings = _settings.copyWith(enableOverlay: enabled);
      await _saveSettings();
      notifyListeners();
    } catch (e) {
      debugPrint('Error toggling overlay: $e');
      rethrow;
    }
  }

  // Statistics Methods

  /// Get current scan statistics
  ScanStatistics getStatistics() {
    return _statistics;
  }

  /// Record a scan result for statistics
  Future<void> recordScanResult(ScannedLink scannedLink) async {
    try {
      final newStats = _statistics.copyWith(
        totalScanned: _statistics.totalScanned + 1,
        threatsDetected: _statistics.threatsDetected + 
            (scannedLink.threats.isNotEmpty ? 1 : 0),
        safeLinks: _statistics.safeLinks + 
            (scannedLink.status == SafetyStatus.safe ? 1 : 0),
        warningLinks: _statistics.warningLinks + 
            (scannedLink.status == SafetyStatus.warning ? 1 : 0),
        dangerousLinks: _statistics.dangerousLinks + 
            (scannedLink.status == SafetyStatus.dangerous ? 1 : 0),
        lastScanTime: scannedLink.scannedAt,
        averageScanTime: _calculateAverageScanTime(scannedLink.scanDuration),
      );
      
      _statistics = newStats;
      await _saveStatistics();
      notifyListeners();
    } catch (e) {
      debugPrint('Error recording scan result: $e');
    }
  }

  /// Reset statistics
  Future<void> resetStatistics() async {
    try {
      _statistics = ScanStatistics.empty();
      await _saveStatistics();
      notifyListeners();
    } catch (e) {
      debugPrint('Error resetting statistics: $e');
      rethrow;
    }
  }

  /// Gets current degradation status
  DegradationStatus? getDegradationStatus() {
    return _degradationService?.getStatus();
  }

  /// Attempts to recover from degraded state
  Future<bool> attemptRecovery() async {
    try {
      final recovered = await _degradationService?.attemptRecovery() ?? false;
      if (recovered) {
        notifyListeners();
      }
      return recovered;
    } catch (e) {
      debugPrint('Error during recovery attempt: $e');
      return false;
    }
  }

  /// Gets available functionality based on current degradation mode
  AvailableFunctionality? getAvailableFunctionality() {
    return _degradationService?.getAvailableFunctionality();
  }

  // Private Methods

  /// Load settings from storage
  Future<void> _loadSettings() async {
    try {
      final settingsJson = _prefs?.getString(_settingsKey);
      if (settingsJson != null) {
        final Map<String, dynamic> json = jsonDecode(settingsJson);
        _settings = ScannerSettings.fromJson(json);
      }
    } catch (e) {
      debugPrint('Error loading settings: $e');
      _settings = ScannerSettings.defaultSettings;
    }
  }

  /// Save settings to storage
  Future<void> _saveSettings() async {
    try {
      final settingsJson = jsonEncode(_settings.toJson());
      await _prefs?.setString(_settingsKey, settingsJson);
    } catch (e) {
      debugPrint('Error saving settings: $e');
    }
  }

  /// Load statistics from storage
  Future<void> _loadStatistics() async {
    try {
      final statisticsJson = _prefs?.getString(_statisticsKey);
      if (statisticsJson != null) {
        final Map<String, dynamic> json = jsonDecode(statisticsJson);
        _statistics = ScanStatistics.fromJson(json);
      }
    } catch (e) {
      debugPrint('Error loading statistics: $e');
      _statistics = ScanStatistics.empty();
    }
  }

  /// Save statistics to storage
  Future<void> _saveStatistics() async {
    try {
      final statisticsJson = jsonEncode(_statistics.toJson());
      await _prefs?.setString(_statisticsKey, statisticsJson);
    } catch (e) {
      debugPrint('Error saving statistics: $e');
    }
  }

  /// Apply current settings to native service
  Future<void> _applySettingsToService() async {
    try {
      // This would communicate settings to the native Android service
      // Implementation depends on the native service interface
      debugPrint('Applying settings to native service: ${_settings.toJson()}');
    } catch (e) {
      debugPrint('Error applying settings to service: $e');
    }
  }

  /// Calculate average scan time
  Duration _calculateAverageScanTime(Duration newScanTime) {
    if (_statistics.totalScanned == 0) {
      return newScanTime;
    }
    
    final totalTime = _statistics.averageScanTime.inMilliseconds * _statistics.totalScanned;
    final newTotalTime = totalTime + newScanTime.inMilliseconds;
    final newAverage = newTotalTime ~/ (_statistics.totalScanned + 1);
    
    return Duration(milliseconds: newAverage);
  }

  @override
  void dispose() {
    super.dispose();
  }
}