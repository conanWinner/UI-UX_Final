import 'dart:async';
import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_monitor.dart';
import '../../features/bubble_protection/data/controllers/bubble_controller.dart';

/// Service for automatic bubble visibility control based on foreground app
class AutomaticBubbleControl extends ChangeNotifier {
  /// Key for storing bubble position in SharedPreferences
  static const String _positionKey = 'bubble_last_position';
  
  /// Key for storing bubble enabled state
  static const String _enabledKey = 'bubble_auto_control_enabled';
  
  /// Debounce delay for app changes to avoid rapid show/hide
  static const Duration _debounceDelay = Duration(milliseconds: 500);
  
  AppMonitor? _appMonitor;
  BubbleController? _bubbleController;
  StreamSubscription<String>? _appChangeSubscription;
  Timer? _debounceTimer;
  
  bool _isEnabled = true;
  bool _isInitialized = false;
  Offset _lastBubblePosition = const Offset(50, 100);
  String? _lastForegroundApp;
  bool _bubbleCurrentlyVisible = false;
  
  /// Whether automatic bubble control is enabled
  bool get isEnabled => _isEnabled;
  
  /// Whether the service is initialized
  bool get isInitialized => _isInitialized;
  
  /// Last known bubble position
  Offset get lastBubblePosition => _lastBubblePosition;
  
  /// Current foreground app
  String? get currentForegroundApp => _appMonitor?.currentForegroundApp;
  
  /// Whether bubble is currently visible
  bool get bubbleCurrentlyVisible => _bubbleCurrentlyVisible;
  
  /// Initialize the automatic bubble control service
  Future<bool> initialize({
    required AppMonitor appMonitor,
    required BubbleController bubbleController,
  }) async {
    if (_isInitialized) {
      debugPrint('AutomaticBubbleControl: Already initialized');
      return true;
    }
    
    try {
      debugPrint('AutomaticBubbleControl: Initializing...');
      
      _appMonitor = appMonitor;
      _bubbleController = bubbleController;
      
      // Load settings from storage
      await _loadSettings();
      
      // Initialize controllers if needed
      if (!_appMonitor!.isInitialized) {
        await _appMonitor!.initialize();
      }
      
      if (!_bubbleController!.isInitialized) {
        await _bubbleController!.initialize();
      }
      
      // Start monitoring if enabled
      if (_isEnabled) {
        await _startMonitoring();
      }
      
      _isInitialized = true;
      debugPrint('AutomaticBubbleControl: Initialized successfully');
      debugPrint('AutomaticBubbleControl: Enabled: $_isEnabled');
      debugPrint('AutomaticBubbleControl: Last position: $_lastBubblePosition');
      
      return true;
    } catch (e) {
      debugPrint('AutomaticBubbleControl: Initialization failed: $e');
      return false;
    }
  }
  
  /// Start automatic bubble control monitoring
  Future<bool> startMonitoring() async {
    if (!_isInitialized) {
      debugPrint('AutomaticBubbleControl: Not initialized');
      return false;
    }
    
    if (!_isEnabled) {
      debugPrint('AutomaticBubbleControl: Disabled, not starting monitoring');
      return false;
    }
    
    return await _startMonitoring();
  }
  
  /// Stop automatic bubble control monitoring
  Future<void> stopMonitoring() async {
    debugPrint('AutomaticBubbleControl: Stopping monitoring...');
    
    _appChangeSubscription?.cancel();
    _appChangeSubscription = null;
    
    _debounceTimer?.cancel();
    _debounceTimer = null;
    
    await _appMonitor?.stopMonitoring();
    
    debugPrint('AutomaticBubbleControl: Monitoring stopped');
  }
  
  /// Enable automatic bubble control
  Future<bool> enable() async {
    if (_isEnabled) return true;
    
    try {
      _isEnabled = true;
      await _saveSettings();
      
      if (_isInitialized) {
        await _startMonitoring();
      }
      
      debugPrint('AutomaticBubbleControl: Enabled');
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('AutomaticBubbleControl: Failed to enable: $e');
      return false;
    }
  }
  
  /// Disable automatic bubble control
  Future<bool> disable() async {
    if (!_isEnabled) return true;
    
    try {
      _isEnabled = false;
      await _saveSettings();
      
      await stopMonitoring();
      
      // Hide bubble if currently visible
      if (_bubbleCurrentlyVisible) {
        await _hideBubbleWithTransition();
      }
      
      debugPrint('AutomaticBubbleControl: Disabled');
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('AutomaticBubbleControl: Failed to disable: $e');
      return false;
    }
  }
  
  /// Manually show bubble (overrides automatic control temporarily)
  Future<bool> showBubbleManually() async {
    if (!_isInitialized || _bubbleController == null) return false;
    
    try {
      await _showBubbleWithTransition();
      debugPrint('AutomaticBubbleControl: Bubble shown manually');
      return true;
    } catch (e) {
      debugPrint('AutomaticBubbleControl: Failed to show bubble manually: $e');
      return false;
    }
  }
  
  /// Manually hide bubble (overrides automatic control temporarily)
  Future<bool> hideBubbleManually() async {
    if (!_isInitialized || _bubbleController == null) return false;
    
    try {
      await _hideBubbleWithTransition();
      debugPrint('AutomaticBubbleControl: Bubble hidden manually');
      return true;
    } catch (e) {
      debugPrint('AutomaticBubbleControl: Failed to hide bubble manually: $e');
      return false;
    }
  }
  
  /// Update bubble position and persist it
  Future<void> updateBubblePosition(Offset newPosition) async {
    if (!_isInitialized) return;
    
    _lastBubblePosition = newPosition;
    await _saveSettings();
    
    // Update bubble controller if bubble is visible
    if (_bubbleCurrentlyVisible && _bubbleController != null) {
      await _bubbleController!.updatePosition(newPosition);
    }
    
    debugPrint('AutomaticBubbleControl: Bubble position updated: $newPosition');
    notifyListeners();
  }
  
  /// Force check current app and update bubble visibility
  Future<void> forceCheckAndUpdate() async {
    if (!_isInitialized || !_isEnabled) return;
    
    debugPrint('AutomaticBubbleControl: Force checking app and updating bubble...');
    await _checkAndUpdateBubbleVisibility();
  }
  
  /// Get statistics about automatic control
  Map<String, dynamic> getStatistics() {
    return {
      'isEnabled': _isEnabled,
      'isInitialized': _isInitialized,
      'bubbleVisible': _bubbleCurrentlyVisible,
      'currentApp': _lastForegroundApp,
      'protectedAppsCount': _appMonitor?.protectedApps.length ?? 0,
      'lastPosition': {
        'x': _lastBubblePosition.dx,
        'y': _lastBubblePosition.dy,
      },
    };
  }
  
  /// Start monitoring app changes
  Future<bool> _startMonitoring() async {
    try {
      debugPrint('AutomaticBubbleControl: Starting monitoring...');
      
      // Start app monitoring
      await _appMonitor!.startMonitoring();
      
      // Listen to app changes
      _appChangeSubscription = _appMonitor!.appChangeStream.listen(
        _onAppChanged,
        onError: (error) {
          debugPrint('AutomaticBubbleControl: App change stream error: $error');
        },
      );
      
      // Initial check
      await _checkAndUpdateBubbleVisibility();
      
      debugPrint('AutomaticBubbleControl: Monitoring started');
      return true;
    } catch (e) {
      debugPrint('AutomaticBubbleControl: Failed to start monitoring: $e');
      return false;
    }
  }
  
  /// Handle app change events
  void _onAppChanged(String packageName) {
    debugPrint('AutomaticBubbleControl: App changed to: $packageName');
    
    // Cancel previous debounce timer
    _debounceTimer?.cancel();
    
    // Debounce rapid app changes
    _debounceTimer = Timer(_debounceDelay, () {
      _checkAndUpdateBubbleVisibility();
    });
  }
  
  /// Check current app and update bubble visibility accordingly
  Future<void> _checkAndUpdateBubbleVisibility() async {
    if (!_isInitialized || !_isEnabled || _appMonitor == null) return;
    
    try {
      final currentApp = _appMonitor!.currentForegroundApp;
      
      // Skip if app hasn't changed
      if (currentApp == _lastForegroundApp) {
        debugPrint('AutomaticBubbleControl: No app change detected, skipping update');
        return;
      }
      
      _lastForegroundApp = currentApp;
      
      debugPrint('AutomaticBubbleControl: Checking visibility for app: $currentApp');
      
      if (currentApp == null) {
        debugPrint('AutomaticBubbleControl: Current app is null, keeping current state');
        return;
      }
      
      final shouldShow = _appMonitor!.isProtectedApp(currentApp);
      
      debugPrint('AutomaticBubbleControl: Should show bubble: $shouldShow');
      debugPrint('AutomaticBubbleControl: Currently visible: $_bubbleCurrentlyVisible');
      
      if (shouldShow && !_bubbleCurrentlyVisible) {
        await _showBubbleWithTransition();
      } else if (!shouldShow && _bubbleCurrentlyVisible) {
        await _hideBubbleWithTransition();
      }
      
      notifyListeners();
    } catch (e) {
      debugPrint('AutomaticBubbleControl: Error checking bubble visibility: $e');
    }
  }
  
  /// Show bubble with smooth transition
  Future<void> _showBubbleWithTransition() async {
    if (_bubbleController == null || _bubbleCurrentlyVisible) return;
    
    try {
      debugPrint('AutomaticBubbleControl: Showing bubble with transition...');
      
      // Update bubble position to last known position
      await _bubbleController!.updatePosition(_lastBubblePosition);
      
      // Show bubble
      await _bubbleController!.showBubble();
      
      _bubbleCurrentlyVisible = true;
      debugPrint('AutomaticBubbleControl: Bubble shown successfully');
    } catch (e) {
      debugPrint('AutomaticBubbleControl: Failed to show bubble: $e');
      _bubbleCurrentlyVisible = false;
    }
  }
  
  /// Hide bubble with smooth transition
  Future<void> _hideBubbleWithTransition() async {
    if (_bubbleController == null || !_bubbleCurrentlyVisible) return;
    
    try {
      debugPrint('AutomaticBubbleControl: Hiding bubble with transition...');
      
      // Save current position before hiding
      _lastBubblePosition = _bubbleController!.lastPosition;
      await _saveSettings();
      
      // Hide bubble
      await _bubbleController!.hideBubble();
      
      _bubbleCurrentlyVisible = false;
      debugPrint('AutomaticBubbleControl: Bubble hidden successfully');
    } catch (e) {
      debugPrint('AutomaticBubbleControl: Failed to hide bubble: $e');
    }
  }
  
  /// Load settings from SharedPreferences
  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Load enabled state
      _isEnabled = prefs.getBool(_enabledKey) ?? true;
      
      // Load last position
      final x = prefs.getDouble('${_positionKey}_x') ?? 50.0;
      final y = prefs.getDouble('${_positionKey}_y') ?? 100.0;
      _lastBubblePosition = Offset(x, y);
      
      debugPrint('AutomaticBubbleControl: Settings loaded - enabled: $_isEnabled, position: $_lastBubblePosition');
    } catch (e) {
      debugPrint('AutomaticBubbleControl: Failed to load settings: $e');
      // Use defaults
      _isEnabled = true;
      _lastBubblePosition = const Offset(50, 100);
    }
  }
  
  /// Save settings to SharedPreferences
  Future<void> _saveSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      await prefs.setBool(_enabledKey, _isEnabled);
      await prefs.setDouble('${_positionKey}_x', _lastBubblePosition.dx);
      await prefs.setDouble('${_positionKey}_y', _lastBubblePosition.dy);
      
      debugPrint('AutomaticBubbleControl: Settings saved');
    } catch (e) {
      debugPrint('AutomaticBubbleControl: Failed to save settings: $e');
    }
  }
  
  @override
  void dispose() {
    debugPrint('AutomaticBubbleControl: Disposing...');
    stopMonitoring();
    super.dispose();
  }
}