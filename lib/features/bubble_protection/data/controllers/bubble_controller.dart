import 'dart:async';
import 'dart:ui';
import 'package:flutter/foundation.dart';

import '../models/bubble_state.dart';
import '../models/bubble_configuration.dart';
import '../services/bubble_method_channel.dart';
import '../services/security_analyzer.dart';

/// Controller for managing bubble state, animations, and interactions
class BubbleController extends ChangeNotifier {

  BubbleState _currentState = BubbleState.hidden;
  BubbleConfiguration _configuration = const BubbleConfiguration();
  
  /// Timer for tracking long press duration
  Timer? _longPressTimer;
  
  /// Whether the controller is initialized
  bool _isInitialized = false;
  
  /// Last known position of the bubble
  Offset _lastPosition = const Offset(50, 100);
  
  /// Whether bubble is currently visible
  bool _isVisible = false;

  /// Current bubble state
  BubbleState get currentState => _currentState;
  
  /// Current bubble configuration
  BubbleConfiguration get configuration => _configuration;
  
  /// Whether bubble is visible
  bool get isVisible => _isVisible;
  
  /// Whether controller is initialized
  bool get isInitialized => _isInitialized;
  
  /// Last known bubble position
  Offset get lastPosition => _lastPosition;

  /// Initialize the bubble controller
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      // Initialize method channel communication
      final success = await BubbleMethodChannel.initialize();
      if (!success) {
        throw Exception('Failed to initialize native bubble service');
      }
      
      _isInitialized = true;
      debugPrint('BubbleController initialized successfully');
    } catch (e) {
      debugPrint('Failed to initialize BubbleController: $e');
      rethrow;
    }
  }

  /// Show the bubble with current configuration
  Future<void> showBubble() async {
    if (!_isInitialized) {
      throw StateError('BubbleController not initialized');
    }
    
    if (!_configuration.isEnabled) {
      debugPrint('Bubble is disabled, not showing');
      return;
    }

    try {
      // Validate state transition
      if (!_currentState.canTransitionTo(BubbleState.normal)) {
        debugPrint('Invalid state transition from $_currentState to normal');
        return;
      }

      // Update state first
      _updateState(BubbleState.normal);
      
      // Call native method to show bubble
      final success = await BubbleMethodChannel.showBubble(
        position: _configuration.position,
        size: _configuration.size,
        color: _configuration.normalColor.value,
        opacity: _configuration.opacity,
      );
      
      if (!success) {
        throw Exception('Failed to show bubble on native side');
      }
      
      _isVisible = true;
      _lastPosition = _configuration.position;
      
      debugPrint('Bubble shown at position: ${_configuration.position}');
    } catch (e) {
      debugPrint('Failed to show bubble: $e');
      _updateState(BubbleState.hidden);
      _isVisible = false;
      rethrow;
    }
  }

  /// Hide the bubble
  Future<void> hideBubble() async {
    if (!_isInitialized) {
      throw StateError('BubbleController not initialized');
    }

    try {
      // Update state first
      _updateState(BubbleState.hidden);
      
      // Call native method to hide bubble
      final success = await BubbleMethodChannel.hideBubble();
      
      if (!success) {
        throw Exception('Failed to hide bubble on native side');
      }
      
      _isVisible = false;
      
      debugPrint('Bubble hidden');
    } catch (e) {
      debugPrint('Failed to hide bubble: $e');
      rethrow;
    }
  }

  /// Update bubble position
  Future<void> updatePosition(Offset newPosition) async {
    if (!_isInitialized || !_isVisible) return;

    try {
      // Update configuration with new position
      _configuration = _configuration.copyWith(position: newPosition);
      _lastPosition = newPosition;
      
      // Update native bubble position
      final success = await BubbleMethodChannel.updatePosition(newPosition);
      
      if (!success) {
        debugPrint('Failed to update bubble position on native side');
        return;
      }
      
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to update bubble position: $e');
    }
  }

  /// Update bubble configuration
  void updateConfiguration(BubbleConfiguration newConfiguration) {
    if (!newConfiguration.isValid) {
      throw ArgumentError('Invalid bubble configuration');
    }
    
    final oldConfiguration = _configuration;
    _configuration = newConfiguration;
    
    // If bubble is visible and position changed, update it
    if (_isVisible && oldConfiguration.position != newConfiguration.position) {
      updatePosition(newConfiguration.position);
    }
    
    notifyListeners();
  }

  /// Handle tap gesture on bubble
  void handleTapGesture() {
    if (!_isVisible || !_currentState.isInteractive) return;
    
    debugPrint('Bubble tap detected');
    
    // Cancel any ongoing long press
    _cancelLongPress();
    
    // Transition to menu expanded state
    if (_currentState.canTransitionTo(BubbleState.menuExpanded)) {
      _updateState(BubbleState.menuExpanded);
    }
  }

  /// Handle long press start
  void handleLongPressStart() {
    if (!_isVisible || !_currentState.isInteractive) return;
    
    debugPrint('Long press started');
    
    // Start timer for long press duration
    _longPressTimer = Timer(_configuration.longPressDuration, () {
      _handleLongPressComplete();
    });
  }

  /// Handle long press end (before completion)
  void handleLongPressEnd() {
    debugPrint('Long press ended');
    _cancelLongPress();
  }

  /// Handle completed long press (3 seconds)
  void _handleLongPressComplete() {
    if (!_isVisible || !_currentState.isInteractive) return;
    
    debugPrint('Long press completed - starting quick scan');
    
    // Transition to scanning state
    if (_currentState.canTransitionTo(BubbleState.scanning)) {
      _updateState(BubbleState.scanning);
      _performQuickScan();
    }
  }

  /// Perform quick scan operation - Flutter handles API calls
  Future<void> _performQuickScan() async {
    try {
      debugPrint('🫧 BubbleController: Starting quick scan...');
      
      // Update bubble appearance for scanning
      await BubbleMethodChannel.updateBubbleState(
        state: 'scanning',
        color: _configuration.scanningColor.value,
      );
      
      // Step 1: Get URLs from native (AccessibilityService)
      debugPrint('🫧 BubbleController: Getting URLs from native...');
      final scannedUrls = await BubbleMethodChannel.scanScreenForUrls();
      
      if (scannedUrls != null && scannedUrls.isNotEmpty) {
        debugPrint('🫧 BubbleController: Found ${scannedUrls.length} URLs on screen: $scannedUrls');
        
        // Step 2: Check URLs safety using Flutter SecurityAnalyzer
        final analyzer = SecurityAnalyzer.instance;
        final results = <ThreatInfo>[];
        
        for (int i = 0; i < scannedUrls.length; i++) {
          final url = scannedUrls[i];
          debugPrint('🫧 BubbleController: Checking URL ${i + 1}/${scannedUrls.length}: $url');
          
          try {
            final result = await analyzer.checkUrlSafety(url);
            results.add(result);
            debugPrint('🫧 BubbleController: URL $url -> ${result.level}');
            
            // If any dangerous threat found, show warning immediately
            if (result.isDangerous) {
              debugPrint('🫧 BubbleController: DANGEROUS threat detected, showing warning!');
              await showWarning();
              debugPrint('Dangerous threat detected: ${result.description}');
              break;
            }
          } catch (e) {
            debugPrint('🫧 BubbleController: Error checking URL $url: $e');
          }
        }
        
        // Log scan results
        final dangerousCount = results.where((r) => r.isDangerous).length;
        final warningCount = results.where((r) => r.isWarning).length;
        final safeCount = results.where((r) => r.isSafe).length;
        
        debugPrint('🫧 BubbleController: Quick scan completed: ${results.length} URLs checked, '
                  '$dangerousCount dangerous, $warningCount warnings, $safeCount safe');
        
        // Show warning if any threats found
        if (dangerousCount > 0 || warningCount > 0) {
          debugPrint('🫧 BubbleController: Threats found, showing warning bubble');
          await showWarning();
        } else {
          debugPrint('🫧 BubbleController: All URLs are safe, no warning needed');
        }
      } else {
        debugPrint('🫧 BubbleController: No URLs found on current screen');
      }
      
      // Return to normal state after scan
      _updateState(BubbleState.normal);
      
      // Update bubble appearance back to normal
      await BubbleMethodChannel.updateBubbleState(
        state: 'normal',
        color: _configuration.normalColor.value,
      );
      
    } catch (e) {
      debugPrint('Quick scan failed: $e');
      _updateState(BubbleState.normal);
      
      // Ensure bubble returns to normal state on error
      try {
        await BubbleMethodChannel.updateBubbleState(
          state: 'normal',
          color: _configuration.normalColor.value,
        );
      } catch (updateError) {
        debugPrint('Failed to update bubble state after error: $updateError');
      }
    }
  }

  /// Show warning state
  Future<void> showWarning() async {
    if (!_isVisible) return;
    
    try {
      _updateState(BubbleState.warning);
      
      // Update bubble appearance for warning
      await BubbleMethodChannel.updateBubbleState(
        state: 'warning',
        color: _configuration.warningColor.value,
      );
      
      debugPrint('Bubble warning state activated');
    } catch (e) {
      debugPrint('Failed to show warning state: $e');
    }
  }

  /// Clear warning state and return to normal
  Future<void> clearWarning() async {
    if (_currentState != BubbleState.warning) return;
    
    try {
      _updateState(BubbleState.normal);
      
      // Update bubble appearance back to normal
      await BubbleMethodChannel.updateBubbleState(
        state: 'normal',
        color: _configuration.normalColor.value,
      );
      
      debugPrint('Bubble warning state cleared');
    } catch (e) {
      debugPrint('Failed to clear warning state: $e');
    }
  }

  /// Collapse expanded menu
  void collapseMenu() {
    if (_currentState == BubbleState.menuExpanded) {
      _updateState(BubbleState.normal);
    }
  }

  /// Update bubble state with validation
  void _updateState(BubbleState newState) {
    if (_currentState == newState) return;
    
    if (!_currentState.canTransitionTo(newState)) {
      debugPrint('Invalid state transition from $_currentState to $newState');
      return;
    }
    
    final oldState = _currentState;
    _currentState = newState;
    
    debugPrint('Bubble state changed: $oldState -> $newState');
    notifyListeners();
  }

  /// Cancel ongoing long press timer
  void _cancelLongPress() {
    _longPressTimer?.cancel();
    _longPressTimer = null;
  }

  @override
  void dispose() {
    _cancelLongPress();
    super.dispose();
  }
}