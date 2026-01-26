import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/bubble_settings.dart';
import '../models/blocked_link_history.dart';

/// Service for managing bubble settings and history persistence
class BubbleSettingsService {
  static const String _settingsKey = 'bubble_settings';
  static const String _historyKey = 'blocked_links_history';
  static const String _whitelistKey = 'url_whitelist';
  
  static BubbleSettingsService? _instance;
  static BubbleSettingsService get instance => _instance ??= BubbleSettingsService._();
  
  BubbleSettingsService._();

  /// Load bubble settings from storage
  Future<BubbleSettings> loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final settingsJson = prefs.getString(_settingsKey);
      
      if (settingsJson != null) {
        final settingsMap = jsonDecode(settingsJson) as Map<String, dynamic>;
        return BubbleSettings.fromMap(settingsMap);
      }
      
      // Return default settings if none exist
      return const BubbleSettings();
    } catch (e) {
      print('Error loading bubble settings: $e');
      return const BubbleSettings();
    }
  }

  /// Save bubble settings to storage
  Future<bool> saveSettings(BubbleSettings settings) async {
    try {
      if (!settings.isValid) {
        throw ArgumentError('Invalid settings provided');
      }
      
      final prefs = await SharedPreferences.getInstance();
      final settingsJson = jsonEncode(settings.toMap());
      
      return await prefs.setString(_settingsKey, settingsJson);
    } catch (e) {
      print('Error saving bubble settings: $e');
      return false;
    }
  }

  /// Load blocked links history from storage
  Future<List<BlockedLinkHistory>> loadHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final historyJson = prefs.getString(_historyKey);
      
      if (historyJson != null) {
        final historyList = jsonDecode(historyJson) as List<dynamic>;
        return historyList
            .map((item) => BlockedLinkHistory.fromMap(item as Map<String, dynamic>))
            .toList();
      }
      
      return [];
    } catch (e) {
      print('Error loading blocked links history: $e');
      return [];
    }
  }

  /// Save blocked links history to storage
  Future<bool> saveHistory(List<BlockedLinkHistory> history) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final historyList = history.map((item) => item.toMap()).toList();
      final historyJson = jsonEncode(historyList);
      
      return await prefs.setString(_historyKey, historyJson);
    } catch (e) {
      print('Error saving blocked links history: $e');
      return false;
    }
  }

  /// Add new blocked link to history
  Future<bool> addBlockedLink(BlockedLinkHistory blockedLink) async {
    try {
      final history = await loadHistory();
      
      // Check if URL already exists in history
      final existingIndex = history.indexWhere((item) => item.url == blockedLink.url);
      
      if (existingIndex != -1) {
        // Update existing entry
        history[existingIndex] = blockedLink;
      } else {
        // Add new entry at the beginning
        history.insert(0, blockedLink);
      }
      
      // Keep only last 1000 entries to prevent storage bloat
      if (history.length > 1000) {
        history.removeRange(1000, history.length);
      }
      
      return await saveHistory(history);
    } catch (e) {
      print('Error adding blocked link to history: $e');
      return false;
    }
  }

  /// Remove blocked link from history
  Future<bool> removeFromHistory(String id) async {
    try {
      final history = await loadHistory();
      history.removeWhere((item) => item.id == id);
      return await saveHistory(history);
    } catch (e) {
      print('Error removing from history: $e');
      return false;
    }
  }

  /// Clear all history
  Future<bool> clearHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return await prefs.remove(_historyKey);
    } catch (e) {
      print('Error clearing history: $e');
      return false;
    }
  }

  /// Load URL whitelist from storage
  Future<Set<String>> loadWhitelist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final whitelistJson = prefs.getString(_whitelistKey);
      
      if (whitelistJson != null) {
        final whitelistList = jsonDecode(whitelistJson) as List<dynamic>;
        return whitelistList.cast<String>().toSet();
      }
      
      return <String>{};
    } catch (e) {
      print('Error loading URL whitelist: $e');
      return <String>{};
    }
  }

  /// Save URL whitelist to storage
  Future<bool> saveWhitelist(Set<String> whitelist) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final whitelistJson = jsonEncode(whitelist.toList());
      
      return await prefs.setString(_whitelistKey, whitelistJson);
    } catch (e) {
      print('Error saving URL whitelist: $e');
      return false;
    }
  }

  /// Add URL to whitelist
  Future<bool> addToWhitelist(String url) async {
    try {
      final whitelist = await loadWhitelist();
      whitelist.add(url);
      
      // Also update history to mark as whitelisted
      final history = await loadHistory();
      final updatedHistory = history.map((item) {
        if (item.url == url) {
          return item.copyWith(isWhitelisted: true);
        }
        return item;
      }).toList();
      
      await saveHistory(updatedHistory);
      return await saveWhitelist(whitelist);
    } catch (e) {
      print('Error adding to whitelist: $e');
      return false;
    }
  }

  /// Remove URL from whitelist
  Future<bool> removeFromWhitelist(String url) async {
    try {
      final whitelist = await loadWhitelist();
      whitelist.remove(url);
      
      // Also update history to mark as not whitelisted
      final history = await loadHistory();
      final updatedHistory = history.map((item) {
        if (item.url == url) {
          return item.copyWith(isWhitelisted: false);
        }
        return item;
      }).toList();
      
      await saveHistory(updatedHistory);
      return await saveWhitelist(whitelist);
    } catch (e) {
      print('Error removing from whitelist: $e');
      return false;
    }
  }

  /// Check if URL is whitelisted
  Future<bool> isWhitelisted(String url) async {
    try {
      final whitelist = await loadWhitelist();
      return whitelist.contains(url);
    } catch (e) {
      print('Error checking whitelist: $e');
      return false;
    }
  }

  /// Search history by query
  Future<List<BlockedLinkHistory>> searchHistory(String query) async {
    try {
      final history = await loadHistory();
      
      if (query.isEmpty) {
        return history;
      }
      
      final lowerQuery = query.toLowerCase();
      return history.where((item) {
        return item.url.toLowerCase().contains(lowerQuery) ||
               item.appName.toLowerCase().contains(lowerQuery) ||
               item.threatDescription.toLowerCase().contains(lowerQuery);
      }).toList();
    } catch (e) {
      print('Error searching history: $e');
      return [];
    }
  }

  /// Filter history by threat level
  Future<List<BlockedLinkHistory>> filterHistoryByThreatLevel(ThreatLevel threatLevel) async {
    try {
      final history = await loadHistory();
      return history.where((item) => item.threatLevel == threatLevel).toList();
    } catch (e) {
      print('Error filtering history by threat level: $e');
      return [];
    }
  }

  /// Filter history by app
  Future<List<BlockedLinkHistory>> filterHistoryByApp(String appPackageName) async {
    try {
      final history = await loadHistory();
      return history.where((item) => item.appPackageName == appPackageName).toList();
    } catch (e) {
      print('Error filtering history by app: $e');
      return [];
    }
  }

  /// Get history statistics
  Future<Map<String, int>> getHistoryStats() async {
    try {
      final history = await loadHistory();
      
      final stats = <String, int>{
        'total': history.length,
        'low': 0,
        'medium': 0,
        'high': 0,
        'critical': 0,
        'whitelisted': 0,
        'continued': 0,
      };
      
      for (final item in history) {
        stats[item.threatLevel.name] = (stats[item.threatLevel.name] ?? 0) + 1;
        if (item.isWhitelisted) stats['whitelisted'] = stats['whitelisted']! + 1;
        if (item.userContinued) stats['continued'] = stats['continued']! + 1;
      }
      
      return stats;
    } catch (e) {
      print('Error getting history stats: $e');
      return {};
    }
  }
}