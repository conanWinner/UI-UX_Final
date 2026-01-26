import 'package:flutter/material.dart';

import '../../data/controllers/bubble_controller.dart';
import '../../data/engines/animation_engine.dart';
import '../../data/handlers/gesture_handler.dart';
import '../../data/models/bubble_state.dart';
import '../../data/models/menu_configuration.dart';
import '../../data/models/menu_option.dart';
import 'expandable_menu_widget.dart';

/// Animated bubble widget with gesture detection and smooth animations
class AnimatedBubbleWidget extends StatefulWidget {
  /// Bubble controller for state management
  final BubbleController controller;
  
  /// Initial position of the bubble
  final Offset initialPosition;
  
  /// Callback when bubble position changes
  final ValueChanged<Offset>? onPositionChanged;
  
  /// Callback when bubble is tapped
  final VoidCallback? onTap;
  
  /// Callback when menu item is selected
  final ValueChanged<MenuOption>? onMenuItemSelected;

  const AnimatedBubbleWidget({
    super.key,
    required this.controller,
    this.initialPosition = const Offset(50, 100),
    this.onPositionChanged,
    this.onTap,
    this.onMenuItemSelected,
  });

  @override
  State<AnimatedBubbleWidget> createState() => _AnimatedBubbleWidgetState();
}

class _AnimatedBubbleWidgetState extends State<AnimatedBubbleWidget>
    with TickerProviderStateMixin {
  
  /// Animation engine for bubble animations
  late AnimationEngine _animationEngine;
  
  /// Gesture handler for touch interactions
  late GestureHandler _gestureHandler;
  
  /// Current position of the bubble
  late Offset _currentPosition;
  
  /// Whether the bubble is currently being dragged
  // bool _isDragging = false;
  
  /// Screen size for boundary calculations
  Size _screenSize = Size.zero;
  
  /// Menu configuration for expandable menu
  late MenuConfiguration _menuConfiguration;

  @override
  void initState() {
    super.initState();
    
    _currentPosition = widget.initialPosition;
    
    // Initialize animation engine
    _animationEngine = AnimationEngine(
      tickerProvider: this,
      animationsEnabled: widget.controller.configuration.animationsEnabled,
    );
    
    // Initialize gesture handler with callbacks
    _gestureHandler = GestureHandler(
      longPressThreshold: widget.controller.configuration.longPressDuration,
      sensitivity: widget.controller.configuration.gestureSensitivity,
      onTap: _handleTap,
      onLongPressStart: _handleLongPressStart,
      onLongPressComplete: _handleLongPressComplete,
      onLongPressCancel: _handleLongPressCancel,
      onDragStart: _handleDragStart,
      onDragUpdate: _handleDragUpdate,
      onDragEnd: _handleDragEnd,
    );
    
    // Listen to controller changes
    widget.controller.addListener(_onControllerChanged);
    
    // Add animation listeners for UI updates
    _animationEngine.addRotationListener(_onAnimationUpdate);
    _animationEngine.addRadarListener(_onAnimationUpdate);
    _animationEngine.addMenuListener(_onAnimationUpdate);
    _animationEngine.addScaleListener(_onAnimationUpdate);
    
    // Initialize menu configuration
    _initializeMenuConfiguration();
  }

  @override
  void dispose() {
    // Remove listeners
    widget.controller.removeListener(_onControllerChanged);
    _animationEngine.removeRotationListener(_onAnimationUpdate);
    _animationEngine.removeRadarListener(_onAnimationUpdate);
    _animationEngine.removeMenuListener(_onAnimationUpdate);
    _animationEngine.removeScaleListener(_onAnimationUpdate);
    
    // Dispose resources
    _animationEngine.dispose();
    _gestureHandler.dispose();
    
    super.dispose();
  }

  /// Initialize menu configuration with default options
  void _initializeMenuConfiguration() {
    final menuOptions = [
      MenuOption.settings(
        onTap: () => _handleMenuAction('settings'),
        subtitle: 'Tùy chỉnh bubble',
      ),
      MenuOption.history(
        onTap: () => _handleMenuAction('history'),
        badgeText: '5', // Example badge
        subtitle: 'Xem link đã chặn',
      ),
      MenuOption.clipboard(
        onTap: () => _handleMenuAction('clipboard'),
        subtitle: 'Kiểm tra clipboard',
      ),
      MenuOption.toggle(
        onTap: () => _handleMenuAction('toggle'),
        isSelected: widget.controller.configuration.isEnabled,
        subtitle: widget.controller.configuration.isEnabled ? 'Đang bảo vệ' : 'Đã tắt',
      ),
    ];
    
    _menuConfiguration = MenuConfiguration.defaultConfig().copyWith(
      options: menuOptions,
      expansionDuration: const Duration(milliseconds: 300),
      collapseDuration: const Duration(milliseconds: 200),
      staggerDelay: const Duration(milliseconds: 50),
      showLabels: true,
      enableHapticFeedback: true,
    );
  }

  /// Handle menu actions
  void _handleMenuAction(String action) {
    debugPrint('AnimatedBubbleWidget: Menu action: $action');
    
    switch (action) {
      case 'settings':
        // Navigate to settings screen
        break;
      case 'history':
        // Navigate to history screen
        break;
      case 'clipboard':
        // Trigger clipboard check - use the private method from controller
        widget.controller.handleLongPressStart();
        // Simulate long press completion after delay
        Future.delayed(widget.controller.configuration.longPressDuration, () {
          // This will trigger the quick scan
        });
        break;
      case 'toggle':
        // Toggle protection by updating configuration
        final newConfig = widget.controller.configuration.copyWith(
          isEnabled: !widget.controller.configuration.isEnabled,
        );
        widget.controller.updateConfiguration(newConfig);
        // Update menu configuration
        _initializeMenuConfiguration();
        break;
    }
  }

  /// Handle controller state changes
  void _onControllerChanged() {
    if (mounted) {
      setState(() {
        // Update animation settings if configuration changed
        _animationEngine.setAnimationsEnabled(
          widget.controller.configuration.animationsEnabled,
        );
      });
    }
  }

  /// Handle animation updates
  void _onAnimationUpdate() {
    if (mounted) {
      setState(() {
        // Trigger rebuild for animation frames
      });
    }
  }

  /// Handle tap gesture
  void _handleTap() {
    debugPrint('AnimatedBubbleWidget: Tap detected');
    
    // Trigger tap animation
    _animationEngine.performTapAnimation();
    
    // Notify controller
    widget.controller.handleTapGesture();
    
    // Call external callback
    widget.onTap?.call();
  }

  /// Handle long press start
  void _handleLongPressStart() {
    debugPrint('AnimatedBubbleWidget: Long press started');
    
    // Trigger scale effect for feedback
    _animationEngine.performScaleEffect();
    
    // Notify controller
    widget.controller.handleLongPressStart();
  }

  /// Handle long press completion
  void _handleLongPressComplete() {
    debugPrint('AnimatedBubbleWidget: Long press completed - starting quick scan');
    
    // Trigger radar effect
    _animationEngine.showRadarEffect();
    
    // The controller will handle the quick scan internally
    // when long press is completed through handleLongPressStart
  }

  /// Handle long press cancellation
  void _handleLongPressCancel() {
    debugPrint('AnimatedBubbleWidget: Long press cancelled');
    
    // Stop any ongoing animations
    _animationEngine.stopAllAnimations();
    
    // Notify controller
    widget.controller.handleLongPressEnd();
  }

  /// Handle drag start
  void _handleDragStart(Offset position) {
    debugPrint('AnimatedBubbleWidget: Drag started at $position');
    
    // setState(() {
    //   _isDragging = true;
    // });
    
    // Stop menu animations when dragging
    _animationEngine.collapseMenu();
  }

  /// Handle drag update
  void _handleDragUpdate(Offset position) {
    setState(() {
      // Calculate new position with boundary constraints
      _currentPosition = _constrainToBounds(position);
    });
    
    // Notify about position change
    widget.onPositionChanged?.call(_currentPosition);
  }

  /// Handle drag end
  void _handleDragEnd(Offset position) {
    debugPrint('AnimatedBubbleWidget: Drag ended at $position');
    
    setState(() {
      // _isDragging = false;
      _currentPosition = _constrainToBounds(position);
    });
    
    // Update controller with final position
    widget.controller.updatePosition(_currentPosition);
    
    // Notify about final position
    widget.onPositionChanged?.call(_currentPosition);
  }

  /// Constrain position to screen boundaries
  Offset _constrainToBounds(Offset position) {
    if (_screenSize == Size.zero) return position;
    
    final bubbleSize = widget.controller.configuration.size;
    final padding = bubbleSize / 2;
    
    final constrainedX = position.dx.clamp(padding, _screenSize.width - padding);
    final constrainedY = position.dy.clamp(padding, _screenSize.height - padding);
    
    return Offset(constrainedX, constrainedY);
  }

  /// Get bubble color based on current state
  Color _getBubbleColor() {
    final config = widget.controller.configuration;
    
    switch (widget.controller.currentState) {
      case BubbleState.warning:
        return config.warningColor;
      case BubbleState.scanning:
        return config.scanningColor;
      case BubbleState.normal:
      case BubbleState.menuExpanded:
      case BubbleState.hidden:
        return config.normalColor;
    }
  }

  /// Build the main bubble widget
  Widget _buildBubble() {
    final config = widget.controller.configuration;
    final bubbleColor = _getBubbleColor();
    
    return Transform.rotate(
      angle: _animationEngine.rotationValue,
      child: Transform.scale(
        scale: _animationEngine.scaleValue,
        child: Container(
          width: config.size,
          height: config.size,
          decoration: BoxDecoration(
            color: bubbleColor.withOpacity(config.opacity),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: bubbleColor.withOpacity(0.3),
                blurRadius: 8,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Icon(
            Icons.security,
            color: Colors.white,
            size: config.size * 0.5,
          ),
        ),
      ),
    );
  }

  /// Build the radar effect overlay
  Widget _buildRadarEffect() {
    if (!_animationEngine.isRadarActive) {
      return const SizedBox.shrink();
    }
    
    final config = widget.controller.configuration;
    final radarSize = config.size * (1 + _animationEngine.radarScale * 2);
    
    return Positioned(
      left: _currentPosition.dx - radarSize / 2,
      top: _currentPosition.dy - radarSize / 2,
      child: Container(
        width: radarSize,
        height: radarSize,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: config.scanningColor.withOpacity(_animationEngine.radarOpacity),
            width: 2,
          ),
        ),
      ),
    );
  }

  /// Build the expandable menu
  Widget _buildExpandableMenu() {
    return ExpandableMenuWidget(
      configuration: _menuConfiguration,
      animationEngine: _animationEngine,
      bubblePosition: _currentPosition,
      screenSize: _screenSize,
      isExpanded: widget.controller.currentState == BubbleState.menuExpanded,
      onMenuItemTap: (option) {
        debugPrint('Menu item tapped: ${option.title}');
        widget.onMenuItemSelected?.call(option);
      },
      onCollapseRequested: () {
        widget.controller.collapseMenu();
      },
      onExpansionChanged: (isExpanded) {
        debugPrint('Menu expansion changed: $isExpanded');
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Get screen size for boundary calculations
    _screenSize = MediaQuery.of(context).size;
    
    if (!widget.controller.isVisible) {
      return const SizedBox.shrink();
    }
    
    return Stack(
      children: [
        // Radar effect (behind bubble)
        _buildRadarEffect(),
        
        // Main bubble
        Positioned(
          left: _currentPosition.dx - widget.controller.configuration.size / 2,
          top: _currentPosition.dy - widget.controller.configuration.size / 2,
          child: GestureDetector(
            onTapDown: _gestureHandler.onTapDown,
            onTapUp: _gestureHandler.onTapUp,
            onTapCancel: _gestureHandler.onTapCancel,
            onPanStart: _gestureHandler.onPanStart,
            onPanUpdate: _gestureHandler.onPanUpdate,
            onPanEnd: _gestureHandler.onPanEnd,
            child: _buildBubble(),
          ),
        ),
        
        // Menu expansion (in front of bubble)
        _buildExpandableMenu(),
      ],
    );
  }
}