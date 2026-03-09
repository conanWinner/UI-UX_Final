import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/url_scan_result.dart';

/// Service to manage URL scan history
class UrlScanHistoryService {
  static const String _historyKey = 'url_scan_history';
  static const int _maxHistorySize = 100;

  static UrlScanHistoryService? _instance;
  static UrlScanHistoryService get instance => _instance ??= UrlScanHistoryService._();
  
  UrlScanHistoryService._();

  SharedPreferences? _prefs;
  final List<UrlScanHistoryItem> _history = [];
  bool _isInitialized = false;

  /// Initialize the service
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      _prefs = await SharedPreferences.getInstance();
      await _loadHistory();
      _isInitialized = true;
    } catch (e) {
      debugPrint('Failed to initialize UrlScanHistoryService: $e');
      _isInitialized = true;
    }
  }

  /// Add scan result to history
  Future<void> addToHistory(UrlScanResult result) async {
    if (!_isInitialized) await initialize();

    final item = UrlScanHistoryItem(
      url: result.url,
      isSafe: result.isSafe,
      riskScore: result.riskScore,
      scannedAt: result.scannedAt,
      description: result.description,
    );

    // Remove duplicate if exists
    _history.removeWhere((h) => h.url == item.url);
    
    // Add to beginning
    _history.insert(0, item);

    // Keep only max size
    if (_history.length > _maxHistorySize) {
      _history.removeRange(_maxHistorySize, _history.length);
    }

    await _saveHistory();
  }

  /// Get all history
  Future<List<UrlScanHistoryItem>> getHistory() async {
    if (!_isInitialized) await initialize();
    return List.unmodifiable(_history);
  }

  /// Get dangerous links only
  Future<List<UrlScanHistoryItem>> getDangerousLinks() async {
    if (!_isInitialized) await initialize();
    return _history.where((item) => !item.isSafe).toList();
  }

  /// Clear all history
  Future<void> clearHistory() async {
    if (!_isInitialized) await initialize();
    _history.clear();
    await _saveHistory();
  }

  /// Remove specific item
  Future<void> removeItem(String url) async {
    if (!_isInitialized) await initialize();
    _history.removeWhere((item) => item.url == url);
    await _saveHistory();
  }

  /// Get statistics
  Future<UrlScanHistoryStats> getStatistics() async {
    if (!_isInitialized) await initialize();

    final total = _history.length;
    final dangerous = _history.where((item) => item.riskScore > 70).length;
    final warning = _history.where((item) => item.riskScore >= 50 && item.riskScore <= 70).length;
    final safe = _history.where((item) => item.riskScore < 50).length;

    return UrlScanHistoryStats(
      totalScans: total,
      dangerousCount: dangerous,
      warningCount: warning,
      safeCount: safe,
    );
  }

  /// Load history from storage
  Future<void> _loadHistory() async {
    try {
      final data = _prefs?.getString(_historyKey);
      if (data != null) {
        final List<dynamic> jsonList = json.decode(data);
        _history.clear();
        _history.addAll(
          jsonList.map((json) => UrlScanHistoryItem.fromJson(json as Map<String, dynamic>))
        );
      }
    } catch (e) {
      debugPrint('Error loading URL scan history: $e');
    }
  }

  /// Save history to storage
  Future<void> _saveHistory() async {
    try {
      final jsonList = _history.map((item) => item.toJson()).toList();
      await _prefs?.setString(_historyKey, json.encode(jsonList));
    } catch (e) {
      debugPrint('Error saving URL scan history: $e');
    }
  }
}

/// URL scan history item
class UrlScanHistoryItem {
  final String url;
  final bool isSafe;
  final int riskScore;
  final DateTime scannedAt;
  final String description;

  const UrlScanHistoryItem({
    required this.url,
    required this.isSafe,
    required this.riskScore,
    required this.scannedAt,
    required this.description,
  });

  Map<String, dynamic> toJson() {
    return {
      'url': url,
      'isSafe': isSafe,
      'riskScore': riskScore,
      'scannedAt': scannedAt.toIso8601String(),
      'description': description,
    };
  }

  factory UrlScanHistoryItem.fromJson(Map<String, dynamic> json) {
    return UrlScanHistoryItem(
      url: json['url'] as String,
      isSafe: json['isSafe'] as bool,
      riskScore: json['riskScore'] as int,
      scannedAt: DateTime.parse(json['scannedAt'] as String),
      description: json['description'] as String? ?? '',
    );
  }
}

/// URL scan history statistics
class UrlScanHistoryStats {
  final int totalScans;
  final int dangerousCount;
  final int warningCount;
  final int safeCount;

  const UrlScanHistoryStats({
    required this.totalScans,
    required this.dangerousCount,
    required this.warningCount,
    required this.safeCount,
  });
}
