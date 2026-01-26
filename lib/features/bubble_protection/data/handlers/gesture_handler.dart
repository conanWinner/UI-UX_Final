import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';

/// Callback types for gesture events
typedef GestureCallback = void Function();
typedef PositionCallback = void Function(Offset position);

/// Gesture handler for bubble interactions with precise timing and feedback
class GestureHandler {
  /// Timer for tracking long press duration
  Timer? _longPressTimer;
  
  /// Whether a long press is currently active
  bool _isLongPressActive = false;
  
  /// Whether a tap is currently in progress
  bool _isTapActive = false;
  
  /// Start time of the current gesture
  DateTime? _gestureStartTime;
  
  /// Position where the gesture started
  Offset? _gestureStartPosition;
  
  /// Threshold for long press duration (3 seconds as per requirements)
  final Duration longPressThreshold;
  
  /// Sensitivity for gesture detection (affects drag threshold)
  final int sensitivity;
  
  /// Callbacks for gesture events
  final GestureCallback? onTap;
  final GestureCallback? onLongPressStart;
  final GestureCallback? onLongPressComplete;
  final GestureCallback? onLongPressCancel;
  final PositionCallback? onDragStart;
  final PositionCallback? onDragUpdate;
  final PositionCallback? onDragEnd;

  GestureHandler({
    this.longPressThreshold = const Duration(seconds: 3),
    this.sensitivity = 5,
    this.onTap,
    this.onLongPressStart,
    this.onLongPressComplete,
    this.onLongPressCancel,
    this.onDragStart,
    this.onDragUpdate,
    this.onDragEnd,
  });

  /// Handle tap down event
  void onTapDown(TapDownDetails details) {
    debugPrint('GestureHandler: Tap down at ${details.localPosition}');
    
    _isTapActive = true;
    _gestureStartTime = DateTime.now();
    _gestureStartPosition = details.localPosition;
    
    // Start long press timer
    _startLongPressTimer();
  }

  /// Handle tap up event
  void onTapUp(TapUpDetails details) {
    debugPrint('GestureHandler: Tap up at ${details.localPosition}');
    
    if (_isTapActive && !_isLongPressActive) {
      // This is a regular tap (not a long press)
      _handleTap();
    }
    
    _resetGestureState();
  }

  /// Handle tap cancel event
  void onTapCancel() {
    debugPrint('GestureHandler: Tap cancelled');
    
    if (_isLongPressActive) {
      _handleLongPressCancel();
    }
    
    _resetGestureState();
  }

  /// Handle drag start event
  void onPanStart(DragStartDetails details) {
    debugPrint('GestureHandler: Drag start at ${details.localPosition}');
    
    // Cancel any ongoing long press when drag starts
    if (_isLongPressActive) {
      _handleLongPressCancel();
    }
    
    _cancelLongPressTimer();
    _gestureStartPosition = details.localPosition;
    
    onDragStart?.call(details.localPosition);
  }

  /// Handle drag update event
  void onPanUpdate(DragUpdateDetails details) {
    debugPrint('GestureHandler: Drag update to ${details.localPosition}');
    
    onDragUpdate?.call(details.localPosition);
  }

  /// Handle drag end event
  void onPanEnd(DragEndDetails details) {
    debugPrint('GestureHandler: Drag ended');
    
    if (_gestureStartPosition != null) {
      onDragEnd?.call(_gestureStartPosition!);
    }
    
    _resetGestureState();
  }

  /// Start the long press timer
  void _startLongPressTimer() {
    _cancelLongPressTimer();
    
    _longPressTimer = Timer(longPressThreshold, () {
      if (_isTapActive && !_isLongPressActive) {
        _handleLongPressComplete();
      }
    });
    
    // Also trigger long press start callback immediately
    if (_isTapActive) {
      _isLongPressActive = true;
      onLongPressStart?.call();
    }
  }

  /// Handle regular tap gesture
  void _handleTap() {
    debugPrint('GestureHandler: Tap gesture detected');
    onTap?.call();
  }

  /// Handle completed long press (3 seconds)
  void _handleLongPressComplete() {
    debugPrint('GestureHandler: Long press completed (${longPressThreshold.inSeconds}s)');
    
    _isLongPressActive = true;
    onLongPressComplete?.call();
  }

  /// Handle cancelled long press
  void _handleLongPressCancel() {
    debugPrint('GestureHandler: Long press cancelled');
    
    if (_isLongPressActive) {
      onLongPressCancel?.call();
    }
  }

  /// Cancel the long press timer
  void _cancelLongPressTimer() {
    _longPressTimer?.cancel();
    _longPressTimer = null;
  }

  /// Reset all gesture state
  void _resetGestureState() {
    _cancelLongPressTimer();
    _isTapActive = false;
    _isLongPressActive = false;
    _gestureStartTime = null;
    _gestureStartPosition = null;
  }

  /// Get current gesture duration
  Duration? get currentGestureDuration {
    if (_gestureStartTime == null) return null;
    return DateTime.now().difference(_gestureStartTime!);
  }

  /// Whether a long press is currently active
  bool get isLongPressActive => _isLongPressActive;

  /// Whether a tap is currently active
  bool get isTapActive => _isTapActive;

  /// Get gesture start position
  Offset? get gestureStartPosition => _gestureStartPosition;

  /// Calculate drag sensitivity threshold based on sensitivity level
  double get dragThreshold {
    // Sensitivity 1 = 20px threshold, Sensitivity 10 = 2px threshold
    return 22.0 - (sensitivity * 2.0);
  }

  /// Dispose of resources
  void dispose() {
    _cancelLongPressTimer();
    _resetGestureState();
  }
}