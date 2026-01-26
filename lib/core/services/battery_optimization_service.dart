import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Service for optimizing battery usage and managing power-aware features
class BatteryOptimizationService {
  static const _channel = MethodChannel('com.example.shieldnet_app/battery');
  
  // Battery monitoring
  Timer? _batteryMonitorTimer;
  int _currentBatteryLevel = 100;
  bool _isLowPowerMode = false;
  bool _isCharging = false;
  
  // Performance tracking
  DateTime _lastOptimizationCheck = DateTime.now();
  final List<double> _cpuUsageHistory = [];
  final List<int> _memoryUsageHistory = [];
  
  // Optimization settings
  BatteryOptimizationLevel _currentLevel = BatteryOptimizationLevel.normal;
  final Map<BatteryOptimizationLevel, OptimizationConfig> _configs = {
    BatteryOptimizationLevel.performance: const OptimizationConfig(
      scanFrequencyMs: 100,
      animationQuality: AnimationQuality.high,
      enableRealTimeMonitoring: true,
      enableBackgroundScanning: true,
      maxConcurrentOperations: 5,
    ),
    BatteryOptimizationLevel.normal: const OptimizationConfig(
      scanFrequencyMs: 300,
      animationQuality: AnimationQuality.medium,
      enableRealTimeMonitoring: true,
      enableBackgroundScanning: true,
      maxConcurrentOperations: 3,
    ),
    BatteryOptimizationLevel.batterySaver: const OptimizationConfig(
      scanFrequencyMs: 1000,
      animationQuality: AnimationQuality.low,
      enableRealTimeMonitoring: false,
      enableBackgroundScanning: false,
      maxConcurrentOperations: 2,
    ),
    BatteryOptimizationLevel.extreme: const OptimizationConfig(
      scanFrequencyMs: 3000,
      animationQuality: AnimationQuality.minimal,
      enableRealTimeMonitoring: false,
      enableBackgroundScanning: false,
      maxConcurrentOperations: 1,
    ),
  };
  
  // Listeners
  final List<VoidCallback> _optimizationListeners = [];
  
  /// Initialize the battery optimization service
  Future<bool> initialize() async {
    try {
      await _setupBatteryMonitoring();
      await _getCurrentBatteryStatus();
      _startPerformanceMonitoring();
      
      debugPrint('Battery optimization service initialized');
      return true;
    } catch (e) {
      debugPrint('Failed to initialize battery optimization service: $e');
      return false;
    }
  }
  
  /// Get current optimization level
  BatteryOptimizationLevel get currentOptimizationLevel => _currentLevel;
  
  /// Get current optimization configuration
  OptimizationConfig get currentConfig => _configs[_currentLevel]!;
  
  /// Get current battery level (0-100)
  int get batteryLevel => _currentBatteryLevel;
  
  /// Check if device is in low power mode
  bool get isLowPowerMode => _isLowPowerMode;
  
  /// Check if device is charging
  bool get isCharging => _isCharging;
  
  /// Manually set optimization level
  void setOptimizationLevel(BatteryOptimizationLevel level) {
    if (_currentLevel != level) {
      _currentLevel = level;
      _notifyOptimizationListeners();
      debugPrint('Battery optimization level changed to: $level');
    }
  }
  
  /// Add listener for optimization changes
  void addOptimizationListener(VoidCallback listener) {
    _optimizationListeners.add(listener);
  }
  
  /// Remove optimization listener
  void removeOptimizationListener(VoidCallback listener) {
    _optimizationListeners.remove(listener);
  }
  
  /// Check if an operation should be performed based on current optimization level
  bool shouldPerformOperation(OperationType operation) {
    final config = currentConfig;
    
    switch (operation) {
      case OperationType.quickScan:
        return _shouldPerformBasedOnFrequency(config.scanFrequencyMs);
        
      case OperationType.realTimeMonitoring:
        return config.enableRealTimeMonitoring;
        
      case OperationType.backgroundScanning:
        return config.enableBackgroundScanning && !_isLowPowerMode;
        
      case OperationType.animation:
        return config.animationQuality != AnimationQuality.minimal;
        
      case OperationType.networkRequest:
        return !_isLowPowerMode || _isCharging;
    }
  }
  
  /// Get recommended animation quality based on current optimization level
  AnimationQuality getRecommendedAnimationQuality() {
    return currentConfig.animationQuality;
  }
  
  /// Get recommended scan frequency in milliseconds
  int getRecommendedScanFrequency() {
    return currentConfig.scanFrequencyMs;
  }
  
  /// Get maximum concurrent operations allowed
  int getMaxConcurrentOperations() {
    return currentConfig.maxConcurrentOperations;
  }
  
  /// Optimize memory usage
  Future<void> optimizeMemoryUsage() async {
    try {
      // Trigger garbage collection
      await _channel.invokeMethod('triggerGarbageCollection');
      
      // Clear caches if in battery saver mode
      if (_currentLevel == BatteryOptimizationLevel.batterySaver ||
          _currentLevel == BatteryOptimizationLevel.extreme) {
        await _channel.invokeMethod('clearCaches');
      }
      
      debugPrint('Memory optimization completed');
    } catch (e) {
      debugPrint('Memory optimization failed: $e');
    }
  }
  
  /// Get battery optimization statistics
  BatteryOptimizationStats getOptimizationStats() {
    final avgCpuUsage = _cpuUsageHistory.isNotEmpty
        ? _cpuUsageHistory.reduce((a, b) => a + b) / _cpuUsageHistory.length
        : 0.0;
    
    final avgMemoryUsage = _memoryUsageHistory.isNotEmpty
        ? _memoryUsageHistory.reduce((a, b) => a + b) / _memoryUsageHistory.length
        : 0;
    
    return BatteryOptimizationStats(
      batteryLevel: _currentBatteryLevel,
      isLowPowerMode: _isLowPowerMode,
      isCharging: _isCharging,
      optimizationLevel: _currentLevel,
      averageCpuUsage: avgCpuUsage,
      averageMemoryUsage: avgMemoryUsage.toDouble(),
      uptime: DateTime.now().difference(_lastOptimizationCheck),
    );
  }
  
  /// Dispose the service
  void dispose() {
    _batteryMonitorTimer?.cancel();
    _optimizationListeners.clear();
  }
  
  // Private helper methods
  
  Future<void> _setupBatteryMonitoring() async {
    // Start periodic battery monitoring
    _batteryMonitorTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => _updateBatteryStatus(),
    );
  }
  
  Future<void> _getCurrentBatteryStatus() async {
    try {
      final batteryInfo = await _channel.invokeMethod('getBatteryInfo');
      if (batteryInfo != null) {
        _currentBatteryLevel = batteryInfo['level'] ?? 100;
        _isCharging = batteryInfo['isCharging'] ?? false;
        _isLowPowerMode = batteryInfo['isLowPowerMode'] ?? false;
        
        _updateOptimizationLevelBasedOnBattery();
      }
    } catch (e) {
      debugPrint('Failed to get battery status: $e');
    }
  }
  
  Future<void> _updateBatteryStatus() async {
    await _getCurrentBatteryStatus();
  }
  
  void _updateOptimizationLevelBasedOnBattery() {
    final previousLevel = _currentLevel;
    
    if (_isLowPowerMode || _currentBatteryLevel < 15) {
      _currentLevel = BatteryOptimizationLevel.extreme;
    } else if (_currentBatteryLevel < 30) {
      _currentLevel = BatteryOptimizationLevel.batterySaver;
    } else if (_isCharging || _currentBatteryLevel > 80) {
      _currentLevel = BatteryOptimizationLevel.performance;
    } else {
      _currentLevel = BatteryOptimizationLevel.normal;
    }
    
    if (previousLevel != _currentLevel) {
      _notifyOptimizationListeners();
      debugPrint('Auto-adjusted optimization level to: $_currentLevel (Battery: $_currentBatteryLevel%, Charging: $_isCharging, LowPower: $_isLowPowerMode)');
    }
  }
  
  void _startPerformanceMonitoring() {
    Timer.periodic(const Duration(seconds: 10), (_) {
      _updatePerformanceMetrics();
    });
  }
  
  Future<void> _updatePerformanceMetrics() async {
    try {
      final performanceInfo = await _channel.invokeMethod('getPerformanceInfo');
      if (performanceInfo != null) {
        final cpuUsage = performanceInfo['cpuUsage']?.toDouble() ?? 0.0;
        final memoryUsage = performanceInfo['memoryUsage'] ?? 0;
        
        _cpuUsageHistory.add(cpuUsage);
        _memoryUsageHistory.add(memoryUsage);
        
        // Keep only recent history
        if (_cpuUsageHistory.length > 20) {
          _cpuUsageHistory.removeAt(0);
        }
        if (_memoryUsageHistory.length > 20) {
          _memoryUsageHistory.removeAt(0);
        }
        
        // Adjust optimization based on performance
        _adjustOptimizationBasedOnPerformance(cpuUsage, memoryUsage.toDouble());
      }
    } catch (e) {
      debugPrint('Failed to update performance metrics: $e');
    }
  }
  
  void _adjustOptimizationBasedOnPerformance(double cpuUsage, double memoryUsage) {
    // If CPU or memory usage is high, consider more aggressive optimization
    if ((cpuUsage > 80 || memoryUsage > 80) && 
        _currentLevel == BatteryOptimizationLevel.performance) {
      setOptimizationLevel(BatteryOptimizationLevel.normal);
    } else if ((cpuUsage > 90 || memoryUsage > 90) && 
               _currentLevel == BatteryOptimizationLevel.normal) {
      setOptimizationLevel(BatteryOptimizationLevel.batterySaver);
    }
  }
  
  bool _shouldPerformBasedOnFrequency(int frequencyMs) {
    final now = DateTime.now();
    final timeSinceLastCheck = now.difference(_lastOptimizationCheck).inMilliseconds;
    
    if (timeSinceLastCheck >= frequencyMs) {
      _lastOptimizationCheck = now;
      return true;
    }
    
    return false;
  }
  
  void _notifyOptimizationListeners() {
    for (final listener in _optimizationListeners) {
      try {
        listener();
      } catch (e) {
        debugPrint('Error notifying optimization listener: $e');
      }
    }
  }
}

/// Battery optimization levels
enum BatteryOptimizationLevel {
  performance,
  normal,
  batterySaver,
  extreme,
}

/// Animation quality levels for battery optimization
enum AnimationQuality {
  minimal,
  low,
  medium,
  high,
}

/// Types of operations that can be optimized
enum OperationType {
  quickScan,
  realTimeMonitoring,
  backgroundScanning,
  animation,
  networkRequest,
}

/// Configuration for different optimization levels
class OptimizationConfig {
  final int scanFrequencyMs;
  final AnimationQuality animationQuality;
  final bool enableRealTimeMonitoring;
  final bool enableBackgroundScanning;
  final int maxConcurrentOperations;
  
  const OptimizationConfig({
    required this.scanFrequencyMs,
    required this.animationQuality,
    required this.enableRealTimeMonitoring,
    required this.enableBackgroundScanning,
    required this.maxConcurrentOperations,
  });
}

/// Battery optimization statistics
class BatteryOptimizationStats {
  final int batteryLevel;
  final bool isLowPowerMode;
  final bool isCharging;
  final BatteryOptimizationLevel optimizationLevel;
  final double averageCpuUsage;
  final double averageMemoryUsage;
  final Duration uptime;
  
  const BatteryOptimizationStats({
    required this.batteryLevel,
    required this.isLowPowerMode,
    required this.isCharging,
    required this.optimizationLevel,
    required this.averageCpuUsage,
    required this.averageMemoryUsage,
    required this.uptime,
  });
  
  @override
  String toString() {
    return 'BatteryOptimizationStats('
           'battery: $batteryLevel%, '
           'level: $optimizationLevel, '
           'cpu: ${averageCpuUsage.toStringAsFixed(1)}%, '
           'memory: ${averageMemoryUsage.toStringAsFixed(1)}MB, '
           'uptime: ${uptime.inMinutes}min)';
  }
}