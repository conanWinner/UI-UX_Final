import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Model for protected app configuration
class ProtectedAppConfig {
  final String packageName;
  final String displayName;
  final bool isEnabled;
  final DateTime addedAt;
  final DateTime? lastUpdated;
  
  const ProtectedAppConfig({
    required this.packageName,
    required this.displayName,
    required this.isEnabled,
    required this.addedAt,
    this.lastUpdated,
  });
  
  /// Create from JSON
  factory ProtectedAppConfig.fromJson(Map<String, dynamic> json) {
    return ProtectedAppConfig(
      packageName: json['packageName'] as String,
      displayName: json['displayName'] as String,
      isEnabled: json['isEnabled'] as bool? ?? true,
      addedAt: DateTime.parse(json['addedAt'] as String),
      lastUpdated: json['lastUpdated'] != null 
          ? DateTime.parse(json['lastUpdated'] as String)
          : null,
    );
  }
  
  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'packageName': packageName,
      'displayName': displayName,
      'isEnabled': isEnabled,
      'addedAt': addedAt.toIso8601String(),
      'lastUpdated': lastUpdated?.toIso8601String(),
    };
  }
  
  /// Create a copy with updated fields
  ProtectedAppConfig copyWith({
    String? packageName,
    String? displayName,
    bool? isEnabled,
    DateTime? addedAt,
    DateTime? lastUpdated,
  }) {
    return ProtectedAppConfig(
      packageName: packageName ?? this.packageName,
      displayName: displayName ?? this.displayName,
      isEnabled: isEnabled ?? this.isEnabled,
      addedAt: addedAt ?? this.addedAt,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
  
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProtectedAppConfig && other.packageName == packageName;
  }
  
  @override
  int get hashCode => packageName.hashCode;
  
  @override
  String toString() {
    return 'ProtectedAppConfig(packageName: $packageName, displayName: $displayName, isEnabled: $isEnabled)';
  }
}

/// Service for managing protected app configurations
class ProtectedAppManager extends ChangeNotifier {
  /// Key for storing protected app configurations
  static const String _configKey = 'protected_app_configs';
  
  /// Default protected app configurations
  static List<ProtectedAppConfig> get _defaultConfigs {
    final defaultDate = DateTime.utc(2024, 1, 1);
    return [
      ProtectedAppConfig(
        packageName: 'com.zing.zalo',
        displayName: 'Zalo',
        isEnabled: true,
        addedAt: defaultDate,
      ),
      ProtectedAppConfig(
        packageName: 'com.facebook.katana',
        displayName: 'Facebook',
        isEnabled: true,
        addedAt: defaultDate,
      ),
      ProtectedAppConfig(
        packageName: 'com.facebook.orca',
        displayName: 'Facebook Messenger',
        isEnabled: true,
        addedAt: defaultDate,
      ),
      ProtectedAppConfig(
        packageName: 'com.google.android.gm',
        displayName: 'Gmail',
        isEnabled: true,
        addedAt: defaultDate,
      ),
      ProtectedAppConfig(
        packageName: 'com.android.email',
        displayName: 'Email',
        isEnabled: true,
        addedAt: defaultDate,
      ),
      ProtectedAppConfig(
        packageName: 'com.android.chrome',
        displayName: 'Chrome',
        isEnabled: true,
        addedAt: defaultDate,
      ),
      ProtectedAppConfig(
        packageName: 'org.mozilla.firefox',
        displayName: 'Firefox',
        isEnabled: true,
        addedAt: defaultDate,
      ),
      ProtectedAppConfig(
        packageName: 'com.microsoft.emmx',
        displayName: 'Microsoft Edge',
        isEnabled: true,
        addedAt: defaultDate,
      ),
    ];
  }
  
  List<ProtectedAppConfig> _configs = [];
  bool _isInitialized = false;
  
  /// All protected app configurations
  List<ProtectedAppConfig> get configs => List.unmodifiable(_configs);
  
  /// Enabled protected app configurations
  List<ProtectedAppConfig> get enabledConfigs => 
      _configs.where((config) => config.isEnabled).toList();
  
  /// Package names of enabled protected apps
  List<String> get enabledPackageNames => 
      enabledConfigs.map((config) => config.packageName).toList();
  
  /// Whether the manager is initialized
  bool get isInitialized => _isInitialized;
  
  /// Initialize the protected app manager
  Future<bool> initialize() async {
    if (_isInitialized) {
      debugPrint('ProtectedAppManager: Already initialized');
      return true;
    }
    
    try {
      debugPrint('ProtectedAppManager: Initializing...');
      
      await _loadConfigurations();
      _isInitialized = true;
      
      debugPrint('ProtectedAppManager: Initialized with ${_configs.length} configurations');
      debugPrint('ProtectedAppManager: ${enabledConfigs.length} apps enabled');
      
      return true;
    } catch (e) {
      debugPrint('ProtectedAppManager: Initialization failed: $e');
      return false;
    }
  }
  
  /// Check if an app is protected and enabled
  bool isProtectedApp(String packageName) {
    final config = _configs.firstWhere(
      (config) => config.packageName == packageName,
      orElse: () => ProtectedAppConfig(
        packageName: '',
        displayName: '',
        isEnabled: false,
        addedAt: DateTime.utc(2024, 1, 1),
      ),
    );
    
    return config.packageName.isNotEmpty && config.isEnabled;
  }
  
  /// Get configuration for a specific app
  ProtectedAppConfig? getAppConfig(String packageName) {
    try {
      return _configs.firstWhere(
        (config) => config.packageName == packageName,
      );
    } catch (e) {
      return null;
    }
  }
  
  /// Add a new protected app
  Future<bool> addProtectedApp({
    required String packageName,
    required String displayName,
    bool isEnabled = true,
  }) async {
    if (_configs.any((config) => config.packageName == packageName)) {
      debugPrint('ProtectedAppManager: App $packageName already exists');
      return false;
    }
    
    try {
      final config = ProtectedAppConfig(
        packageName: packageName,
        displayName: displayName,
        isEnabled: isEnabled,
        addedAt: DateTime.now(),
      );
      
      _configs.add(config);
      await _saveConfigurations();
      
      debugPrint('ProtectedAppManager: Added protected app: $packageName ($displayName)');
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('ProtectedAppManager: Failed to add protected app: $e');
      return false;
    }
  }
  
  /// Update an existing protected app configuration
  Future<bool> updateProtectedApp({
    required String packageName,
    String? displayName,
    bool? isEnabled,
  }) async {
    final index = _configs.indexWhere(
      (config) => config.packageName == packageName,
    );
    
    if (index == -1) {
      debugPrint('ProtectedAppManager: App $packageName not found');
      return false;
    }
    
    try {
      final currentConfig = _configs[index];
      final updatedConfig = currentConfig.copyWith(
        displayName: displayName,
        isEnabled: isEnabled,
        lastUpdated: DateTime.now(),
      );
      
      _configs[index] = updatedConfig;
      await _saveConfigurations();
      
      debugPrint('ProtectedAppManager: Updated protected app: $packageName');
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('ProtectedAppManager: Failed to update protected app: $e');
      return false;
    }
  }
  
  /// Remove a protected app
  Future<bool> removeProtectedApp(String packageName) async {
    final index = _configs.indexWhere(
      (config) => config.packageName == packageName,
    );
    
    if (index == -1) {
      debugPrint('ProtectedAppManager: App $packageName not found');
      return false;
    }
    
    try {
      _configs.removeAt(index);
      await _saveConfigurations();
      
      debugPrint('ProtectedAppManager: Removed protected app: $packageName');
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('ProtectedAppManager: Failed to remove protected app: $e');
      return false;
    }
  }
  
  /// Enable or disable a protected app
  Future<bool> setAppEnabled(String packageName, bool isEnabled) async {
    return await updateProtectedApp(
      packageName: packageName,
      isEnabled: isEnabled,
    );
  }
  
  /// Enable all protected apps
  Future<bool> enableAllApps() async {
    try {
      for (int i = 0; i < _configs.length; i++) {
        if (!_configs[i].isEnabled) {
          _configs[i] = _configs[i].copyWith(
            isEnabled: true,
            lastUpdated: DateTime.now(),
          );
        }
      }
      
      await _saveConfigurations();
      debugPrint('ProtectedAppManager: Enabled all apps');
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('ProtectedAppManager: Failed to enable all apps: $e');
      return false;
    }
  }
  
  /// Disable all protected apps
  Future<bool> disableAllApps() async {
    try {
      for (int i = 0; i < _configs.length; i++) {
        if (_configs[i].isEnabled) {
          _configs[i] = _configs[i].copyWith(
            isEnabled: false,
            lastUpdated: DateTime.now(),
          );
        }
      }
      
      await _saveConfigurations();
      debugPrint('ProtectedAppManager: Disabled all apps');
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('ProtectedAppManager: Failed to disable all apps: $e');
      return false;
    }
  }
  
  /// Reset to default protected apps
  Future<bool> resetToDefaults() async {
    try {
      _configs = List.from(_defaultConfigs);
      await _saveConfigurations();
      
      debugPrint('ProtectedAppManager: Reset to default configurations');
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('ProtectedAppManager: Failed to reset to defaults: $e');
      return false;
    }
  }
  
  /// Import configurations from a list of package names
  Future<bool> importFromPackageNames(List<String> packageNames) async {
    try {
      final newConfigs = <ProtectedAppConfig>[];
      
      for (final packageName in packageNames) {
        // Skip if already exists
        if (_configs.any((config) => config.packageName == packageName)) {
          continue;
        }
        
        // Create configuration with package name as display name
        final config = ProtectedAppConfig(
          packageName: packageName,
          displayName: _getDisplayNameFromPackage(packageName),
          isEnabled: true,
          addedAt: DateTime.now(),
        );
        
        newConfigs.add(config);
      }
      
      _configs.addAll(newConfigs);
      await _saveConfigurations();
      
      debugPrint('ProtectedAppManager: Imported ${newConfigs.length} new configurations');
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('ProtectedAppManager: Failed to import configurations: $e');
      return false;
    }
  }
  
  /// Get statistics about protected apps
  Map<String, int> getStatistics() {
    return {
      'total': _configs.length,
      'enabled': enabledConfigs.length,
      'disabled': _configs.length - enabledConfigs.length,
    };
  }
  
  /// Load configurations from SharedPreferences
  Future<void> _loadConfigurations() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final configsJson = prefs.getString(_configKey);
      
      if (configsJson != null && configsJson.isNotEmpty) {
        final List<dynamic> configsList = jsonDecode(configsJson);
        _configs = configsList
            .map((json) => ProtectedAppConfig.fromJson(json))
            .toList();
        
        debugPrint('ProtectedAppManager: Loaded ${_configs.length} configurations from storage');
      } else {
        // Use default configurations if none saved
        _configs = List.from(_defaultConfigs);
        await _saveConfigurations(); // Save defaults
        debugPrint('ProtectedAppManager: Using default configurations (${_configs.length})');
      }
    } catch (e) {
      debugPrint('ProtectedAppManager: Failed to load configurations: $e');
      _configs = List.from(_defaultConfigs);
    }
  }
  
  /// Save configurations to SharedPreferences
  Future<void> _saveConfigurations() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final configsJson = jsonEncode(
        _configs.map((config) => config.toJson()).toList(),
      );
      
      await prefs.setString(_configKey, configsJson);
      debugPrint('ProtectedAppManager: Configurations saved to storage');
    } catch (e) {
      debugPrint('ProtectedAppManager: Failed to save configurations: $e');
      rethrow;
    }
  }
  
  /// Generate display name from package name
  String _getDisplayNameFromPackage(String packageName) {
    // Extract app name from package name
    final parts = packageName.split('.');
    if (parts.isNotEmpty) {
      final appName = parts.last;
      // Capitalize first letter
      return appName.isNotEmpty 
          ? appName[0].toUpperCase() + appName.substring(1)
          : packageName;
    }
    return packageName;
  }
  
  @override
  void dispose() {
    debugPrint('ProtectedAppManager: Disposing...');
    super.dispose();
  }
}