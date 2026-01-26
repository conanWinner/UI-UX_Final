import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'protected_app_manager.dart';

/// Service for monitoring foreground app changes and managing protected apps
class AppMonitor extends ChangeNotifier {
  static const String _channelName = 'com.example.shieldnet_app/app_monitor';
  static const MethodChannel _methodChannel = MethodChannel(_channelName);
  
  /// Timeout duration for method channel calls
  static const Duration _methodTimeout = Duration(seconds: 5);
  
  String? _currentForegroundApp;
  ProtectedAppManager? _protectedAppManager;
  StreamController<String>? _appChangeController;
  Timer? _monitoringTimer;
  bool _isMonitoring = false;
  
  /// Current foreground app package name
  String? get currentForegroundApp => _currentForegroundApp;
  
  /// Protected app manager instance
  ProtectedAppManager? get protectedAppManager => _protectedAppManager;
  
  /// List of protected apps (enabled only)
  List<String> get protectedApps => _protectedAppManager?.enabledPackageNames ?? [];
  
  /// Stream of app changes
  Stream<String> get appChangeStream => _appChangeController?.stream ?? const Stream.empty();
  
  /// Whether monitoring is active
  bool get isMonitoring => _isMonitoring;
  
  /// Whether the service is initialized
  bool get isInitialized => _protectedAppManager?.isInitialized ?? false;
  
  /// Initialize the app monitor service
  Future<bool> initialize() async {
    try {
      debugPrint('AppMonitor: Initializing...');
      
      // Initialize protected app manager
      _protectedAppManager = ProtectedAppManager();
      await _protectedAppManager!.initialize();
      
      // Initialize app change stream
      _appChangeController = StreamController<String>.broadcast();
      
      // Get initial foreground app
      await _updateCurrentForegroundApp();
      
      debugPrint('AppMonitor: Initialized successfully');
      debugPrint('AppMonitor: Protected apps (${protectedApps.length}): $protectedApps');
      debugPrint('AppMonitor: Current foreground app: $_currentForegroundApp');
      
      return true;
    } catch (e) {
      debugPrint('AppMonitor: Initialization failed: $e');
      return false;
    }
  }
  
  /// Start monitoring foreground app changes
  Future<bool> startMonitoring() async {
    if (_isMonitoring) {
      debugPrint('AppMonitor: Already monitoring');
      return true;
    }
    
    try {
      debugPrint('AppMonitor: Starting monitoring...');
      
      // Start periodic monitoring as fallback
      _monitoringTimer = Timer.periodic(
        const Duration(seconds: 2),
        (_) => _checkForegroundAppChange(),
      );
      
      _isMonitoring = true;
      debugPrint('AppMonitor: Monitoring started');
      return true;
    } catch (e) {
      debugPrint('AppMonitor: Failed to start monitoring: $e');
      return false;
    }
  }
  
  /// Stop monitoring foreground app changes
  Future<void> stopMonitoring() async {
    if (!_isMonitoring) return;
    
    debugPrint('AppMonitor: Stopping monitoring...');
    
    _monitoringTimer?.cancel();
    _monitoringTimer = null;
    _isMonitoring = false;
    
    debugPrint('AppMonitor: Monitoring stopped');
  }
  
  /// Get current foreground app package name
  Future<String?> getCurrentForegroundApp() async {
    try {
      final result = await _methodChannel
          .invokeMethod<String>('getCurrentForegroundApp')
          .timeout(_methodTimeout);
      
      return result;
    } on TimeoutException {
      debugPrint('AppMonitor: Get foreground app timed out');
      return null;
    } on PlatformException catch (e) {
      debugPrint('AppMonitor: Platform exception during get foreground app: ${e.message}');
      return null;
    } catch (e) {
      debugPrint('AppMonitor: Unexpected error during get foreground app: $e');
      return null;
    }
  }
  
  /// Check if an app is protected (should show bubble)
  bool isProtectedApp(String packageName) {
    final isProtected = _protectedAppManager?.isProtectedApp(packageName) ?? false;
    debugPrint('AppMonitor: isProtectedApp($packageName) = $isProtected');
    return isProtected;
  }
  
  /// Add an app to the protected list
  Future<bool> addProtectedApp(String packageName, {String? displayName}) async {
    if (_protectedAppManager == null) {
      debugPrint('AppMonitor: ProtectedAppManager not initialized');
      return false;
    }
    
    final success = await _protectedAppManager!.addProtectedApp(
      packageName: packageName,
      displayName: displayName ?? packageName,
    );
    
    if (success) {
      await _syncProtectedAppsWithNative();
      notifyListeners();
    }
    
    return success;
  }
  
  /// Remove an app from the protected list
  Future<bool> removeProtectedApp(String packageName) async {
    if (_protectedAppManager == null) {
      debugPrint('AppMonitor: ProtectedAppManager not initialized');
      return false;
    }
    
    final success = await _protectedAppManager!.removeProtectedApp(packageName);
    
    if (success) {
      await _syncProtectedAppsWithNative();
      notifyListeners();
    }
    
    return success;
  }
  
  /// Set the complete list of protected apps
  Future<bool> setProtectedApps(List<String> apps) async {
    if (_protectedAppManager == null) {
      debugPrint('AppMonitor: ProtectedAppManager not initialized');
      return false;
    }
    
    try {
      // Clear existing and add new apps
      await _protectedAppManager!.resetToDefaults();
      await _protectedAppManager!.importFromPackageNames(apps);
      
      await _syncProtectedAppsWithNative();
      notifyListeners();
      
      debugPrint('AppMonitor: Set protected apps (${apps.length}): $apps');
      return true;
    } catch (e) {
      debugPrint('AppMonitor: Failed to set protected apps: $e');
      return false;
    }
  }
  
  /// Enable or disable a protected app
  Future<bool> setAppEnabled(String packageName, bool isEnabled) async {
    if (_protectedAppManager == null) {
      debugPrint('AppMonitor: ProtectedAppManager not initialized');
      return false;
    }
    
    final success = await _protectedAppManager!.setAppEnabled(packageName, isEnabled);
    
    if (success) {
      await _syncProtectedAppsWithNative();
      notifyListeners();
    }
    
    return success;
  }
  
  /// Reset to default protected apps
  Future<bool> resetToDefaultProtectedApps() async {
    if (_protectedAppManager == null) {
      debugPrint('AppMonitor: ProtectedAppManager not initialized');
      return false;
    }
    
    final success = await _protectedAppManager!.resetToDefaults();
    
    if (success) {
      await _syncProtectedAppsWithNative();
      notifyListeners();
    }
    
    return success;
  }
  
  /// Check if current foreground app should show bubble
  bool shouldShowBubble() {
    if (_currentForegroundApp == null) return false;
    return isProtectedApp(_currentForegroundApp!);
  }
  
  /// Register app change listener (callback-based)
  void registerAppChangeListener(void Function(String packageName) listener) {
    appChangeStream.listen(listener);
  }
  
  /// Sync protected apps with native Android
  Future<void> _syncProtectedAppsWithNative() async {
    try {
      final apps = protectedApps;
      await _methodChannel.invokeMethod('setProtectedApps', {
        'apps': apps,
      }).timeout(_methodTimeout);
      
      debugPrint('AppMonitor: Protected apps synced with native (${apps.length})');
    } catch (e) {
      debugPrint('AppMonitor: Failed to sync protected apps with native: $e');
    }
  }
  
  /// Update current foreground app
  Future<void> _updateCurrentForegroundApp() async {
    final app = await getCurrentForegroundApp();
    if (app != _currentForegroundApp) {
      final previousApp = _currentForegroundApp;
      _currentForegroundApp = app;
      
      debugPrint('AppMonitor: Foreground app changed: $previousApp → $app');
      
      if (app != null) {
        _appChangeController?.add(app);
        notifyListeners();
      }
    }
  }
  
  /// Check for foreground app changes (periodic fallback)
  Future<void> _checkForegroundAppChange() async {
    try {
      await _updateCurrentForegroundApp();
    } catch (e) {
      debugPrint('AppMonitor: Error checking foreground app change: $e');
    }
  }
  
  @override
  void dispose() {
    debugPrint('AppMonitor: Disposing...');
    stopMonitoring();
    _appChangeController?.close();
    super.dispose();
  }
}