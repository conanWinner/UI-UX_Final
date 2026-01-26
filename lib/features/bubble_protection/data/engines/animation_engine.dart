import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/menu_configuration.dart';

/// Animation engine for bubble interactions with smooth 360° rotation and effects
class AnimationEngine {
  /// Animation controller for rotation animations
  late AnimationController _rotationController;
  
  /// Animation controller for radar effect
  late AnimationController _radarController;
  
  /// Animation controller for menu expansion
  late AnimationController _menuController;
  
  /// Animation controller for scaling effects
  late AnimationController _scaleController;
  
  /// Animation controller for menu background overlay
  late AnimationController _menuBackgroundController;
  
  /// List of animation controllers for staggered menu items
  final List<AnimationController> _menuItemControllers = [];
  
  /// Current menu configuration
  MenuConfiguration? _currentMenuConfig;
  
  /// Rotation animation (0 to 2π for 360°)
  late Animation<double> _rotationAnimation;
  
  /// Radar effect animation (expanding circle)
  late Animation<double> _radarAnimation;
  
  /// Menu expansion animation
  late Animation<double> _menuExpansionAnimation;
  
  /// Scale animation for bubble
  late Animation<double> _scaleAnimation;
  
  /// Radar opacity animation
  late Animation<double> _radarOpacityAnimation;
  
  /// Menu background opacity animation
  late Animation<double> _menuBackgroundAnimation;
  
  /// List of animations for individual menu items
  final List<Animation<double>> _menuItemAnimations = [];
  
  /// List of position animations for menu items
  final List<Animation<Offset>> _menuItemPositionAnimations = [];
  
  /// Whether animations are currently enabled
  bool _animationsEnabled;
  
  /// Ticker provider for animations
  final TickerProvider tickerProvider;

  AnimationEngine({
    required this.tickerProvider,
    bool animationsEnabled = true,
  }) : _animationsEnabled = animationsEnabled {
    _initializeAnimations();
  }

  /// Initialize all animation controllers and animations
  void _initializeAnimations() {
    // Rotation controller - 800ms for smooth 360° rotation
    _rotationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: tickerProvider,
    );
    
    // Radar controller - 1500ms for expanding radar effect
    _radarController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: tickerProvider,
    );
    
    // Menu controller - 300ms for quick menu expansion
    _menuController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: tickerProvider,
    );
    
    // Scale controller - 200ms for quick scale effects
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: tickerProvider,
    );
    
    // Menu background controller - 250ms for background fade
    _menuBackgroundController = AnimationController(
      duration: const Duration(milliseconds: 250),
      vsync: tickerProvider,
    );

    // Create rotation animation with smooth curve
    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: 2 * math.pi, // Full 360° rotation
    ).animate(CurvedAnimation(
      parent: _rotationController,
      curve: Curves.easeInOut,
    ));

    // Create radar animation with expanding effect
    _radarAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _radarController,
      curve: Curves.easeOut,
    ));

    // Create radar opacity animation (fade out as it expands)
    _radarOpacityAnimation = Tween<double>(
      begin: 0.8,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _radarController,
      curve: Curves.easeOut,
    ));

    // Create menu expansion animation
    _menuExpansionAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _menuController,
      curve: Curves.elasticOut,
    ));

    // Create scale animation
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _scaleController,
      curve: Curves.elasticOut,
    ));
    
    // Create menu background animation
    _menuBackgroundAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _menuBackgroundController,
      curve: Curves.easeOut,
    ));
  }

  /// Perform smooth 360-degree rotation animation
  Future<void> performRotation360() async {
    if (!_animationsEnabled) {
      debugPrint('AnimationEngine: Animations disabled, skipping rotation');
      return;
    }

    try {
      debugPrint('AnimationEngine: Starting 360° rotation');
      
      // Reset rotation to start position
      _rotationController.reset();
      
      // Start rotation animation
      await _rotationController.forward();
      
      debugPrint('AnimationEngine: 360° rotation completed');
    } catch (e) {
      debugPrint('AnimationEngine: Rotation animation failed: $e');
    }
  }

  /// Show radar effect with expanding circle animation
  Future<void> showRadarEffect() async {
    if (!_animationsEnabled) {
      debugPrint('AnimationEngine: Animations disabled, skipping radar effect');
      return;
    }

    try {
      debugPrint('AnimationEngine: Starting radar effect');
      
      // Reset radar animation
      _radarController.reset();
      
      // Start radar animation
      await _radarController.forward();
      
      debugPrint('AnimationEngine: Radar effect completed');
    } catch (e) {
      debugPrint('AnimationEngine: Radar effect animation failed: $e');
    }
  }

  /// Expand menu with smooth animation based on configuration
  Future<void> expandMenu([MenuConfiguration? config]) async {
    if (!_animationsEnabled) {
      debugPrint('AnimationEngine: Animations disabled, skipping menu expansion');
      return;
    }

    try {
      debugPrint('AnimationEngine: Expanding menu');
      
      // Update menu configuration if provided
      if (config != null) {
        _currentMenuConfig = config;
        _setupMenuItemAnimations(config);
      }
      
      // Start background animation if enabled
      if (_currentMenuConfig?.showBackground == true) {
        _menuBackgroundController.forward();
      }
      
      // Choose animation style based on configuration
      switch (_currentMenuConfig?.animationStyle ?? MenuAnimationStyle.staggered) {
        case MenuAnimationStyle.fade:
          await _expandMenuFade();
          break;
        case MenuAnimationStyle.scale:
          await _expandMenuScale();
          break;
        case MenuAnimationStyle.slide:
          await _expandMenuSlide();
          break;
        case MenuAnimationStyle.staggered:
          await _expandMenuStaggered();
          break;
        case MenuAnimationStyle.spring:
          await _expandMenuSpring();
          break;
      }
      
      debugPrint('AnimationEngine: Menu expansion completed');
    } catch (e) {
      debugPrint('AnimationEngine: Menu expansion failed: $e');
    }
  }

  /// Collapse menu with smooth animation
  Future<void> collapseMenu() async {
    if (!_animationsEnabled) {
      debugPrint('AnimationEngine: Animations disabled, skipping menu collapse');
      return;
    }

    try {
      debugPrint('AnimationEngine: Collapsing menu');
      
      // Choose animation style based on configuration
      switch (_currentMenuConfig?.animationStyle ?? MenuAnimationStyle.staggered) {
        case MenuAnimationStyle.fade:
          await _collapseMenuFade();
          break;
        case MenuAnimationStyle.scale:
          await _collapseMenuScale();
          break;
        case MenuAnimationStyle.slide:
          await _collapseMenuSlide();
          break;
        case MenuAnimationStyle.staggered:
          await _collapseMenuStaggered();
          break;
        case MenuAnimationStyle.spring:
          await _collapseMenuSpring();
          break;
      }
      
      // Collapse background
      if (_currentMenuConfig?.showBackground == true) {
        await _menuBackgroundController.reverse();
      }
      
      debugPrint('AnimationEngine: Menu collapse completed');
    } catch (e) {
      debugPrint('AnimationEngine: Menu collapse failed: $e');
    }
  }

  /// Setup menu item animations based on configuration
  void _setupMenuItemAnimations(MenuConfiguration config) {
    // Clear existing controllers and animations
    for (final controller in _menuItemControllers) {
      controller.dispose();
    }
    _menuItemControllers.clear();
    _menuItemAnimations.clear();
    _menuItemPositionAnimations.clear();
    
    // Create controllers and animations for each menu item
    for (int i = 0; i < config.options.length; i++) {
      final controller = AnimationController(
        duration: config.expansionDuration,
        vsync: tickerProvider,
      );
      _menuItemControllers.add(controller);
      
      // Create scale/opacity animation for the item
      final animation = Tween<double>(
        begin: 0.0,
        end: 1.0,
      ).animate(CurvedAnimation(
        parent: controller,
        curve: Curves.elasticOut,
      ));
      _menuItemAnimations.add(animation);
      
      // Create position animation for slide effects
      final positionAnimation = Tween<Offset>(
        begin: Offset.zero,
        end: Offset.zero, // Will be updated based on expansion direction
      ).animate(CurvedAnimation(
        parent: controller,
        curve: Curves.easeOutBack,
      ));
      _menuItemPositionAnimations.add(positionAnimation);
    }
  }
  
  /// Expand menu with fade animation
  Future<void> _expandMenuFade() async {
    await _menuController.forward();
    
    // Animate all items simultaneously with fade
    final futures = _menuItemControllers.map((controller) => controller.forward());
    await Future.wait(futures);
  }
  
  /// Collapse menu with fade animation
  Future<void> _collapseMenuFade() async {
    // Reverse all items simultaneously
    final futures = _menuItemControllers.map((controller) => controller.reverse());
    await Future.wait(futures);
    
    await _menuController.reverse();
  }
  
  /// Expand menu with scale animation
  Future<void> _expandMenuScale() async {
    await _menuController.forward();
    
    // Animate all items simultaneously with scale
    final futures = _menuItemControllers.map((controller) => controller.forward());
    await Future.wait(futures);
  }
  
  /// Collapse menu with scale animation
  Future<void> _collapseMenuScale() async {
    // Reverse all items simultaneously
    final futures = _menuItemControllers.map((controller) => controller.reverse());
    await Future.wait(futures);
    
    await _menuController.reverse();
  }
  
  /// Expand menu with slide animation
  Future<void> _expandMenuSlide() async {
    await _menuController.forward();
    
    // Animate all items simultaneously with slide
    final futures = _menuItemControllers.map((controller) => controller.forward());
    await Future.wait(futures);
  }
  
  /// Collapse menu with slide animation
  Future<void> _collapseMenuSlide() async {
    // Reverse all items simultaneously
    final futures = _menuItemControllers.map((controller) => controller.reverse());
    await Future.wait(futures);
    
    await _menuController.reverse();
  }
  
  /// Expand menu with staggered animation
  Future<void> _expandMenuStaggered() async {
    await _menuController.forward();
    
    // Animate items with staggered delay
    final staggerDelay = _currentMenuConfig?.staggerDelay ?? const Duration(milliseconds: 50);
    
    for (int i = 0; i < _menuItemControllers.length; i++) {
      if (i > 0) {
        await Future.delayed(staggerDelay);
      }
      _menuItemControllers[i].forward();
    }
    
    // Wait for the last animation to complete
    if (_menuItemControllers.isNotEmpty) {
      await _menuItemControllers.last.forward();
    }
  }
  
  /// Collapse menu with staggered animation
  Future<void> _collapseMenuStaggered() async {
    // Reverse items with staggered delay (reverse order)
    final staggerDelay = _currentMenuConfig?.staggerDelay ?? const Duration(milliseconds: 30);
    
    for (int i = _menuItemControllers.length - 1; i >= 0; i--) {
      if (i < _menuItemControllers.length - 1) {
        await Future.delayed(staggerDelay);
      }
      _menuItemControllers[i].reverse();
    }
    
    // Wait for the last animation to complete
    if (_menuItemControllers.isNotEmpty) {
      await _menuItemControllers.first.reverse();
    }
    
    await _menuController.reverse();
  }
  
  /// Expand menu with spring animation
  Future<void> _expandMenuSpring() async {
    await _menuController.forward();
    
    // Animate items with spring effect (slight delay between items)
    for (int i = 0; i < _menuItemControllers.length; i++) {
      if (i > 0) {
        await Future.delayed(const Duration(milliseconds: 30));
      }
      _menuItemControllers[i].forward();
    }
  }
  
  /// Collapse menu with spring animation
  Future<void> _collapseMenuSpring() async {
    // Reverse all items simultaneously for spring collapse
    final futures = _menuItemControllers.map((controller) => controller.reverse());
    await Future.wait(futures);
    
    await _menuController.reverse();
  }

  /// Perform scale animation (for feedback effects)
  Future<void> performScaleEffect() async {
    if (!_animationsEnabled) {
      debugPrint('AnimationEngine: Animations disabled, skipping scale effect');
      return;
    }

    try {
      debugPrint('AnimationEngine: Starting scale effect');
      
      // Scale up then back down
      await _scaleController.forward();
      await _scaleController.reverse();
      
      debugPrint('AnimationEngine: Scale effect completed');
    } catch (e) {
      debugPrint('AnimationEngine: Scale effect failed: $e');
    }
  }

  /// Perform combined rotation and menu expansion
  Future<void> performTapAnimation() async {
    if (!_animationsEnabled) {
      debugPrint('AnimationEngine: Animations disabled, skipping tap animation');
      return;
    }

    try {
      debugPrint('AnimationEngine: Starting tap animation sequence');
      
      // Perform rotation and menu expansion simultaneously
      await Future.wait([
        performRotation360(),
        expandMenu(),
      ]);
      
      debugPrint('AnimationEngine: Tap animation sequence completed');
    } catch (e) {
      debugPrint('AnimationEngine: Tap animation sequence failed: $e');
    }
  }

  /// Perform long press animation sequence
  Future<void> performLongPressAnimation() async {
    if (!_animationsEnabled) {
      debugPrint('AnimationEngine: Animations disabled, skipping long press animation');
      return;
    }

    try {
      debugPrint('AnimationEngine: Starting long press animation sequence');
      
      // Perform scale effect then radar effect
      await performScaleEffect();
      await showRadarEffect();
      
      debugPrint('AnimationEngine: Long press animation sequence completed');
    } catch (e) {
      debugPrint('AnimationEngine: Long press animation sequence failed: $e');
    }
  }

  /// Reset all animations to initial state
  void resetAllAnimations() {
    debugPrint('AnimationEngine: Resetting all animations');
    
    _rotationController.reset();
    _radarController.reset();
    _menuController.reset();
    _scaleController.reset();
    _menuBackgroundController.reset();
    
    for (final controller in _menuItemControllers) {
      controller.reset();
    }
  }

  /// Stop all running animations
  void stopAllAnimations() {
    debugPrint('AnimationEngine: Stopping all animations');
    
    _rotationController.stop();
    _radarController.stop();
    _menuController.stop();
    _scaleController.stop();
    _menuBackgroundController.stop();
    
    for (final controller in _menuItemControllers) {
      controller.stop();
    }
  }

  /// Enable or disable animations
  void setAnimationsEnabled(bool enabled) {
    _animationsEnabled = enabled;
    debugPrint('AnimationEngine: Animations ${enabled ? 'enabled' : 'disabled'}');
  }

  /// Get current rotation value (0 to 2π)
  double get rotationValue => _rotationAnimation.value;

  /// Get current radar scale value (0 to 1)
  double get radarScale => _radarAnimation.value;

  /// Get current radar opacity value (0.8 to 0)
  double get radarOpacity => _radarOpacityAnimation.value;

  /// Get current menu expansion value (0 to 1)
  double get menuExpansion => _menuExpansionAnimation.value;

  /// Get current scale value (1.0 to 1.2)
  double get scaleValue => _scaleAnimation.value;
  
  /// Get current menu background opacity (0 to 1)
  double get menuBackgroundOpacity => _menuBackgroundAnimation.value;
  
  /// Get menu item animation values
  List<double> get menuItemValues => _menuItemAnimations.map((anim) => anim.value).toList();
  
  /// Get menu item position values
  List<Offset> get menuItemPositions => _menuItemPositionAnimations.map((anim) => anim.value).toList();

  /// Whether rotation animation is running
  bool get isRotating => _rotationController.isAnimating;

  /// Whether radar animation is running
  bool get isRadarActive => _radarController.isAnimating;

  /// Whether menu is expanded
  bool get isMenuExpanded => _menuController.value > 0.5;

  /// Whether any animation is currently running
  bool get isAnimating => 
      _rotationController.isAnimating ||
      _radarController.isAnimating ||
      _menuController.isAnimating ||
      _scaleController.isAnimating ||
      _menuBackgroundController.isAnimating ||
      _menuItemControllers.any((controller) => controller.isAnimating);

  /// Add listener to rotation animation
  void addRotationListener(VoidCallback listener) {
    _rotationAnimation.addListener(listener);
  }

  /// Add listener to radar animation
  void addRadarListener(VoidCallback listener) {
    _radarAnimation.addListener(listener);
  }

  /// Add listener to menu animation
  void addMenuListener(VoidCallback listener) {
    _menuExpansionAnimation.addListener(listener);
  }

  /// Add listener to scale animation
  void addScaleListener(VoidCallback listener) {
    _scaleAnimation.addListener(listener);
  }
  
  /// Add listener to menu background animation
  void addMenuBackgroundListener(VoidCallback listener) {
    _menuBackgroundAnimation.addListener(listener);
  }
  
  /// Add listener to specific menu item animation
  void addMenuItemListener(int index, VoidCallback listener) {
    if (index >= 0 && index < _menuItemAnimations.length) {
      _menuItemAnimations[index].addListener(listener);
    }
  }

  /// Remove listener from rotation animation
  void removeRotationListener(VoidCallback listener) {
    _rotationAnimation.removeListener(listener);
  }

  /// Remove listener from radar animation
  void removeRadarListener(VoidCallback listener) {
    _radarAnimation.removeListener(listener);
  }

  /// Remove listener from menu animation
  void removeMenuListener(VoidCallback listener) {
    _menuExpansionAnimation.removeListener(listener);
  }

  /// Remove listener from scale animation
  void removeScaleListener(VoidCallback listener) {
    _scaleAnimation.removeListener(listener);
  }
  
  /// Remove listener from menu background animation
  void removeMenuBackgroundListener(VoidCallback listener) {
    _menuBackgroundAnimation.removeListener(listener);
  }
  
  /// Remove listener from specific menu item animation
  void removeMenuItemListener(int index, VoidCallback listener) {
    if (index >= 0 && index < _menuItemAnimations.length) {
      _menuItemAnimations[index].removeListener(listener);
    }
  }

  /// Dispose of all animation controllers
  void dispose() {
    debugPrint('AnimationEngine: Disposing animation controllers');
    
    _rotationController.dispose();
    _radarController.dispose();
    _menuController.dispose();
    _scaleController.dispose();
    _menuBackgroundController.dispose();
    
    for (final controller in _menuItemControllers) {
      controller.dispose();
    }
    _menuItemControllers.clear();
    _menuItemAnimations.clear();
    _menuItemPositionAnimations.clear();
  }
}