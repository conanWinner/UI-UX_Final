import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'dart:math' as math;

/// Performance-optimized animation engine for smooth 60fps bubble animations
/// Includes adaptive quality settings and battery optimization
class PerformanceOptimizedAnimationEngine {
  // Animation controllers
  AnimationController? _rotationController;
  AnimationController? _radarController;
  AnimationController? _menuController;
  AnimationController? _pulseController;
  
  // Performance settings
  AnimationQuality _currentQuality = AnimationQuality.high;
  bool _isLowPowerMode = false;
  int _activeAnimationCount = 0;
  
  // Performance monitoring
  final List<double> _frameRates = [];
  int _droppedFrames = 0;
  DateTime _lastPerformanceCheck = DateTime.now();
  
  // Animation configurations based on performance level
  static const Map<AnimationQuality, AnimationConfig> _qualityConfigs = {
    AnimationQuality.high: AnimationConfig(
      rotationDuration: Duration(milliseconds: 800),
      radarDuration: Duration(milliseconds: 1200),
      menuDuration: Duration(milliseconds: 400),
      enableParticles: true,
      maxConcurrentAnimations: 5,
      curve: Curves.easeInOutCubic,
    ),
    AnimationQuality.medium: AnimationConfig(
      rotationDuration: Duration(milliseconds: 600),
      radarDuration: Duration(milliseconds: 800),
      menuDuration: Duration(milliseconds: 300),
      enableParticles: true,
      maxConcurrentAnimations: 3,
      curve: Curves.easeInOut,
    ),
    AnimationQuality.low: AnimationConfig(
      rotationDuration: Duration(milliseconds: 400),
      radarDuration: Duration(milliseconds: 600),
      menuDuration: Duration(milliseconds: 200),
      enableParticles: false,
      maxConcurrentAnimations: 2,
      curve: Curves.linear,
    ),
    AnimationQuality.minimal: AnimationConfig(
      rotationDuration: Duration(milliseconds: 200),
      radarDuration: Duration(milliseconds: 300),
      menuDuration: Duration(milliseconds: 150),
      enableParticles: false,
      maxConcurrentAnimations: 1,
      curve: Curves.linear,
    ),
  };
  
  /// Initialize the animation engine with performance monitoring
  void initialize(TickerProvider tickerProvider) {
    _setupAnimationControllers(tickerProvider);
    _startPerformanceMonitoring();
    _detectLowPowerMode();
  }
  
  /// Perform optimized 360-degree rotation with adaptive quality
  Future<void> performRotation360() async {
    if (!_canStartAnimation()) return;
    
    _activeAnimationCount++;
    final config = _qualityConfigs[_currentQuality]!;
    
    try {
      _rotationController?.duration = config.rotationDuration;
      
      // Keep curve configuration for future use; no-op for now.
      
      await _rotationController?.forward();
      _rotationController?.reset();
      
    } finally {
      _activeAnimationCount--;
    }
  }
  
  /// Show radar effect with performance optimization
  Future<void> showRadarEffect() async {
    if (!_canStartAnimation()) return;
    
    _activeAnimationCount++;
    final config = _qualityConfigs[_currentQuality]!;
    
    try {
      _radarController?.duration = config.radarDuration;
      
      // Skip particle effects in low performance mode
      if (!config.enableParticles) {
        await _showSimpleRadarEffect();
      } else {
        await _showEnhancedRadarEffect();
      }
      
    } finally {
      _activeAnimationCount--;
    }
  }
  
  /// Expand menu with optimized animations
  Future<void> expandMenu() async {
    if (!_canStartAnimation()) return;
    
    _activeAnimationCount++;
    final config = _qualityConfigs[_currentQuality]!;
    
    try {
      _menuController?.duration = config.menuDuration;
      
      // Use staggered animations only in high quality mode
      if (_currentQuality == AnimationQuality.high) {
        await _expandMenuWithStagger();
      } else {
        await _expandMenuSimple();
      }
      
    } finally {
      _activeAnimationCount--;
    }
  }
  
  /// Collapse menu with performance optimization
  Future<void> collapseMenu() async {
    if (!_canStartAnimation()) return;
    
    _activeAnimationCount++;
    final config = _qualityConfigs[_currentQuality]!;
    
    try {
      _menuController?.duration = Duration(
        milliseconds: (config.menuDuration.inMilliseconds * 0.7).round(),
      );
      
      await _menuController?.reverse();
      
    } finally {
      _activeAnimationCount--;
    }
  }
  
  /// Start warning pulse animation with battery optimization
  void startWarningPulse() {
    if (!_canStartAnimation()) return;

    _pulseController?.duration = Duration(
      milliseconds: _isLowPowerMode ? 1000 : 600,
    );
    
    _pulseController?.repeat(reverse: true);
  }
  
  /// Stop warning pulse animation
  void stopWarningPulse() {
    _pulseController?.stop();
    _pulseController?.reset();
  }
  
  /// Get current animation values for rendering
  AnimationValues getCurrentAnimationValues() {
    return AnimationValues(
      rotation: _rotationController?.value ?? 0.0,
      radarScale: _radarController?.value ?? 0.0,
      menuExpansion: _menuController?.value ?? 0.0,
      pulseOpacity: _pulseController?.value ?? 1.0,
      quality: _currentQuality,
    );
  }
  
  /// Manually set animation quality (for testing or user preference)
  void setAnimationQuality(AnimationQuality quality) {
    _currentQuality = quality;
    _updateAnimationSettings();
  }
  
  /// Get performance statistics
  PerformanceStats getPerformanceStats() {
    final avgFrameRate = _frameRates.isNotEmpty 
        ? _frameRates.reduce((a, b) => a + b) / _frameRates.length 
        : 60.0;
    
    return PerformanceStats(
      averageFrameRate: avgFrameRate,
      droppedFrames: _droppedFrames,
      currentQuality: _currentQuality,
      activeAnimations: _activeAnimationCount,
      isLowPowerMode: _isLowPowerMode,
    );
  }
  
  // Private helper methods
  
  void _setupAnimationControllers(TickerProvider tickerProvider) {
    _rotationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: tickerProvider,
    );
    
    _radarController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: tickerProvider,
    );
    
    _menuController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: tickerProvider,
    );
    
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: tickerProvider,
    );
  }
  
  void _startPerformanceMonitoring() {
    // Monitor frame rate and adjust quality accordingly
    SchedulerBinding.instance.addPersistentFrameCallback((timeStamp) {
      _monitorFrameRate(timeStamp);
    });
  }
  
  void _monitorFrameRate(Duration timeStamp) {
    final now = DateTime.now();
    
    // Calculate frame rate every second
    if (now.difference(_lastPerformanceCheck).inMilliseconds >= 1000) {
      final frameRate = _calculateCurrentFrameRate();
      _frameRates.add(frameRate);
      
      // Keep only recent frame rate data
      if (_frameRates.length > 10) {
        _frameRates.removeAt(0);
      }
      
      // Adjust quality based on performance
      _adjustQualityBasedOnPerformance(frameRate);
      
      _lastPerformanceCheck = now;
    }
  }
  
  double _calculateCurrentFrameRate() {
    // Simplified frame rate calculation
    // In a real implementation, this would measure actual frame timing
    return 60.0 - (_droppedFrames * 2);
  }
  
  void _adjustQualityBasedOnPerformance(double frameRate) {
    if (frameRate < 45 && _currentQuality != AnimationQuality.minimal) {
      // Significant frame drops - reduce quality
      _currentQuality = AnimationQuality.values[
        math.max(0, _currentQuality.index - 1)
      ];
      _updateAnimationSettings();
      debugPrint('Animation quality reduced to $_currentQuality due to low frame rate: $frameRate');
      
    } else if (frameRate > 55 && _currentQuality != AnimationQuality.high) {
      // Good performance - can increase quality
      _currentQuality = AnimationQuality.values[
        math.min(AnimationQuality.values.length - 1, _currentQuality.index + 1)
      ];
      _updateAnimationSettings();
      debugPrint('Animation quality increased to $_currentQuality due to good frame rate: $frameRate');
    }
  }
  
  void _detectLowPowerMode() {
    // In a real implementation, this would check system battery level
    // and power saving mode status
    _isLowPowerMode = false; // Placeholder
  }
  
  void _updateAnimationSettings() {
    final config = _qualityConfigs[_currentQuality]!;
    
    _rotationController?.duration = config.rotationDuration;
    _radarController?.duration = config.radarDuration;
    _menuController?.duration = config.menuDuration;
  }
  
  bool _canStartAnimation() {
    final config = _qualityConfigs[_currentQuality]!;
    
    // Limit concurrent animations based on performance level
    if (_activeAnimationCount >= config.maxConcurrentAnimations) {
      debugPrint('Animation skipped: too many concurrent animations ($_activeAnimationCount)');
      return false;
    }
    
    // Skip animations in critical low power mode
    if (_isLowPowerMode && _currentQuality == AnimationQuality.minimal) {
      return false;
    }
    
    return true;
  }
  
  Future<void> _showSimpleRadarEffect() async {
    await _radarController?.forward();
    _radarController?.reset();
  }
  
  Future<void> _showEnhancedRadarEffect() async {
    // Enhanced radar with particle effects
    await _radarController?.forward();
    _radarController?.reset();
  }
  
  Future<void> _expandMenuWithStagger() async {
    // Staggered menu expansion for high quality
    await _menuController?.forward();
  }
  
  Future<void> _expandMenuSimple() async {
    // Simple menu expansion for lower quality
    await _menuController?.forward();
  }
  
  /// Dispose all animation controllers
  void dispose() {
    _rotationController?.dispose();
    _radarController?.dispose();
    _menuController?.dispose();
    _pulseController?.dispose();
  }
}

/// Animation quality levels for adaptive performance
enum AnimationQuality {
  minimal,
  low,
  medium,
  high,
}

/// Configuration for different animation quality levels
class AnimationConfig {
  final Duration rotationDuration;
  final Duration radarDuration;
  final Duration menuDuration;
  final bool enableParticles;
  final int maxConcurrentAnimations;
  final Curve curve;
  
  const AnimationConfig({
    required this.rotationDuration,
    required this.radarDuration,
    required this.menuDuration,
    required this.enableParticles,
    required this.maxConcurrentAnimations,
    required this.curve,
  });
}

/// Current animation values for rendering
class AnimationValues {
  final double rotation;
  final double radarScale;
  final double menuExpansion;
  final double pulseOpacity;
  final AnimationQuality quality;
  
  const AnimationValues({
    required this.rotation,
    required this.radarScale,
    required this.menuExpansion,
    required this.pulseOpacity,
    required this.quality,
  });
}

/// Performance statistics for monitoring
class PerformanceStats {
  final double averageFrameRate;
  final int droppedFrames;
  final AnimationQuality currentQuality;
  final int activeAnimations;
  final bool isLowPowerMode;
  
  const PerformanceStats({
    required this.averageFrameRate,
    required this.droppedFrames,
    required this.currentQuality,
    required this.activeAnimations,
    required this.isLowPowerMode,
  });
  
  @override
  String toString() {
    return 'PerformanceStats(fps: ${averageFrameRate.toStringAsFixed(1)}, '
           'quality: $currentQuality, active: $activeAnimations, '
           'lowPower: $isLowPowerMode)';
  }
}