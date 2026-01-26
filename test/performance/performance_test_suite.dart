import 'package:flutter_test/flutter_test.dart';
import 'dart:math' as math;

/// Performance testing utilities for the bubble system
class PerformanceTestSuite {
  static const int defaultIterations = 100;
  static const Duration maxAcceptableTime = Duration(milliseconds: 100);
  
  /// Test operation performance with statistical analysis
  static Future<PerformanceResult> testOperationPerformance(
    String operationName,
    Future<void> Function() operation, {
    int iterations = defaultIterations,
    Duration? maxTime,
  }) async {
    final times = <int>[];
    final errors = <String>[];
    
    for (int i = 0; i < iterations; i++) {
      final stopwatch = Stopwatch()..start();
      
      try {
        await operation();
        stopwatch.stop();
        times.add(stopwatch.elapsedMicroseconds);
      } catch (e) {
        stopwatch.stop();
        errors.add('Iteration $i: $e');
        times.add(-1); // Mark as failed
      }
    }
    
    return PerformanceResult(
      operationName: operationName,
      iterations: iterations,
      times: times,
      errors: errors,
      maxAcceptableTime: maxTime ?? maxAcceptableTime,
    );
  }
  
  /// Test memory usage during operation
  static Future<MemoryResult> testMemoryUsage(
    String operationName,
    Future<void> Function() operation,
  ) async {
    // Simplified memory testing - in real implementation would use actual memory monitoring
    final initialMemory = _getCurrentMemoryUsage();
    
    await operation();
    
    final finalMemory = _getCurrentMemoryUsage();
    final memoryDelta = finalMemory - initialMemory;
    
    return MemoryResult(
      operationName: operationName,
      initialMemory: initialMemory,
      finalMemory: finalMemory,
      memoryDelta: memoryDelta,
    );
  }
  
  static int _getCurrentMemoryUsage() {
    // Placeholder - would use actual memory monitoring
    return math.Random().nextInt(100) + 50; // MB
  }
}

class PerformanceResult {
  final String operationName;
  final int iterations;
  final List<int> times;
  final List<String> errors;
  final Duration maxAcceptableTime;
  
  PerformanceResult({
    required this.operationName,
    required this.iterations,
    required this.times,
    required this.errors,
    required this.maxAcceptableTime,
  });
  
  double get averageTimeMs => _getValidTimes().isEmpty ? 0 : 
      _getValidTimes().reduce((a, b) => a + b) / _getValidTimes().length / 1000;
  
  int get minTimeMs => _getValidTimes().isEmpty ? 0 : 
      _getValidTimes().reduce(math.min) ~/ 1000;
  
  int get maxTimeMs => _getValidTimes().isEmpty ? 0 : 
      _getValidTimes().reduce(math.max) ~/ 1000;
  
  double get successRate => (iterations - errors.length) / iterations;
  
  bool get passesPerformanceTest => 
      averageTimeMs <= maxAcceptableTime.inMilliseconds && successRate >= 0.95;
  
  List<int> _getValidTimes() => times.where((t) => t >= 0).toList();
}

class MemoryResult {
  final String operationName;
  final int initialMemory;
  final int finalMemory;
  final int memoryDelta;
  
  MemoryResult({
    required this.operationName,
    required this.initialMemory,
    required this.finalMemory,
    required this.memoryDelta,
  });
  
  bool get hasMemoryLeak => memoryDelta > 10; // MB threshold
}