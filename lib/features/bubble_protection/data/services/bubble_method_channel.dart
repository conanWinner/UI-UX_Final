import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Service for handling method channel communication with native Android bubble implementation
class BubbleMethodChannel {
  static const String _channelName = 'shieldnet_bubble';
  static const MethodChannel _methodChannel = MethodChannel(_channelName);
  
  /// Timeout duration for method channel calls
  static const Duration _methodTimeout = Duration(seconds: 10);
  
  /// Initialize the method channel and native bubble service
  static Future<bool> initialize() async {
    try {
      final result = await _methodChannel
          .invokeMethod<bool>('initialize')
          .timeout(_methodTimeout);
      
      debugPrint('Bubble method channel initialized: $result');
      return result ?? false;
    } on TimeoutException {
      debugPrint('Bubble initialization timed out');
      return false;
    } on PlatformException catch (e) {
      debugPrint('Platform exception during bubble initialization: ${e.message}');
      return false;
    } catch (e) {
      debugPrint('Unexpected error during bubble initialization: $e');
      return false;
    }
  }

  /// Show bubble at specified position with given properties
  static Future<bool> showBubble({
    required Offset position,
    required double size,
    required int color,
    required double opacity,
  }) async {
    try {
      final result = await _methodChannel
          .invokeMethod<bool>('showBubble', {
            'x': position.dx,
            'y': position.dy,
            'size': size,
            'color': color,
            'opacity': opacity,
          })
          .timeout(_methodTimeout);
      
      debugPrint('Show bubble result: $result');
      return result ?? false;
    } on TimeoutException {
      debugPrint('Show bubble timed out');
      return false;
    } on PlatformException catch (e) {
      debugPrint('Platform exception during show bubble: ${e.message}');
      return false;
    } catch (e) {
      debugPrint('Unexpected error during show bubble: $e');
      return false;
    }
  }

  /// Hide the bubble
  static Future<bool> hideBubble() async {
    try {
      final result = await _methodChannel
          .invokeMethod<bool>('hideBubble')
          .timeout(_methodTimeout);
      
      debugPrint('Hide bubble result: $result');
      return result ?? false;
    } on TimeoutException {
      debugPrint('Hide bubble timed out');
      return false;
    } on PlatformException catch (e) {
      debugPrint('Platform exception during hide bubble: ${e.message}');
      return false;
    } catch (e) {
      debugPrint('Unexpected error during hide bubble: $e');
      return false;
    }
  }

  /// Update bubble position
  static Future<bool> updatePosition(Offset position) async {
    try {
      final result = await _methodChannel
          .invokeMethod<bool>('updatePosition', {
            'x': position.dx,
            'y': position.dy,
          })
          .timeout(_methodTimeout);
      
      return result ?? false;
    } on TimeoutException {
      debugPrint('Update position timed out');
      return false;
    } on PlatformException catch (e) {
      debugPrint('Platform exception during update position: ${e.message}');
      return false;
    } catch (e) {
      debugPrint('Unexpected error during update position: $e');
      return false;
    }
  }

  /// Update bubble state and appearance
  static Future<bool> updateBubbleState({
    required String state,
    required int color,
  }) async {
    try {
      final result = await _methodChannel
          .invokeMethod<bool>('updateBubbleState', {
            'state': state,
            'color': color,
          })
          .timeout(_methodTimeout);
      
      return result ?? false;
    } on TimeoutException {
      debugPrint('Update bubble state timed out');
      return false;
    } on PlatformException catch (e) {
      debugPrint('Platform exception during update bubble state: ${e.message}');
      return false;
    } catch (e) {
      debugPrint('Unexpected error during update bubble state: $e');
      return false;
    }
  }

  /// Perform quick scan using accessibility service
  static Future<Map<String, dynamic>?> performQuickScan() async {
    try {
      final result = await _methodChannel
          .invokeMethod<Map<Object?, Object?>>('performQuickScan')
          .timeout(_methodTimeout);
      
      if (result == null) return null;
      
      // Convert to proper Map<String, dynamic>
      return Map<String, dynamic>.from(result);
    } on TimeoutException {
      debugPrint('Quick scan timed out');
      return null;
    } on PlatformException catch (e) {
      debugPrint('Platform exception during quick scan: ${e.message}');
      return null;
    } catch (e) {
      debugPrint('Unexpected error during quick scan: $e');
      return null;
    }
  }

  /// Scan screen for URLs only (without API checking)
  static Future<List<String>?> scanScreenForUrls() async {
    try {
      final result = await _methodChannel
          .invokeMethod<List<Object?>>('scanScreenForUrls')
          .timeout(_methodTimeout);
      
      if (result == null) return null;
      
      // Convert to List<String>
      return result.cast<String>();
    } on TimeoutException {
      debugPrint('Screen URL scan timed out');
      return null;
    } on PlatformException catch (e) {
      debugPrint('Platform exception during screen URL scan: ${e.message}');
      return null;
    } catch (e) {
      debugPrint('Unexpected error during screen URL scan: $e');
      return null;
    }
  }

  /// Scan screen for both text content and links (new comprehensive method)
  static Future<Map<String, dynamic>?> scanContentAndLinks() async {
    try {
      final result = await _methodChannel
          .invokeMethod<Map<Object?, Object?>>('scanContentAndLinks')
          .timeout(_methodTimeout);
      
      if (result == null) return null;
      
      // Convert to proper Map<String, dynamic>
      return Map<String, dynamic>.from(result);
    } on TimeoutException {
      debugPrint('Combined screen scan timed out');
      return null;
    } on PlatformException catch (e) {
      debugPrint('Platform exception during combined screen scan: ${e.message}');
      return null;
    } catch (e) {
      debugPrint('Unexpected error during combined screen scan: $e');
      return null;
    }
  }

  /// Check if app monitoring is available
  static Future<bool> isAppMonitoringAvailable() async {
    try {
      final result = await _methodChannel
          .invokeMethod<bool>('isAppMonitoringAvailable')
          .timeout(_methodTimeout);
      
      return result ?? false;
    } on TimeoutException {
      debugPrint('App monitoring check timed out');
      return false;
    } on PlatformException catch (e) {
      debugPrint('Platform exception during app monitoring check: ${e.message}');
      return false;
    } catch (e) {
      debugPrint('Unexpected error during app monitoring check: $e');
      return false;
    }
  }

  /// Get current foreground app package name
  static Future<String?> getCurrentForegroundApp() async {
    try {
      final result = await _methodChannel
          .invokeMethod<String>('getCurrentForegroundApp')
          .timeout(_methodTimeout);
      
      return result;
    } on TimeoutException {
      debugPrint('Get foreground app timed out');
      return null;
    } on PlatformException catch (e) {
      debugPrint('Platform exception during get foreground app: ${e.message}');
      return null;
    } catch (e) {
      debugPrint('Unexpected error during get foreground app: $e');
      return null;
    }
  }

  /// Check if an app is protected (should show bubble)
  static Future<bool> isProtectedApp(String packageName) async {
    try {
      final result = await _methodChannel
          .invokeMethod<bool>('isProtectedApp', {
            'packageName': packageName,
          })
          .timeout(_methodTimeout);
      
      return result ?? false;
    } on TimeoutException {
      debugPrint('Protected app check timed out');
      return false;
    } on PlatformException catch (e) {
      debugPrint('Platform exception during protected app check: ${e.message}');
      return false;
    } catch (e) {
      debugPrint('Unexpected error during protected app check: $e');
      return false;
    }
  }

  /// Enable real-time browser monitoring
  static Future<bool> enableBrowserMonitoring() async {
    try {
      final result = await _methodChannel
          .invokeMethod<bool>('enableBrowserMonitoring')
          .timeout(_methodTimeout);
      
      return result ?? false;
    } on TimeoutException {
      debugPrint('Enable browser monitoring timed out');
      return false;
    } on PlatformException catch (e) {
      debugPrint('Platform exception during enable browser monitoring: ${e.message}');
      return false;
    } catch (e) {
      debugPrint('Unexpected error during enable browser monitoring: $e');
      return false;
    }
  }

  /// Disable real-time browser monitoring
  static Future<bool> disableBrowserMonitoring() async {
    try {
      final result = await _methodChannel
          .invokeMethod<bool>('disableBrowserMonitoring')
          .timeout(_methodTimeout);
      
      return result ?? false;
    } on TimeoutException {
      debugPrint('Disable browser monitoring timed out');
      return false;
    } on PlatformException catch (e) {
      debugPrint('Platform exception during disable browser monitoring: ${e.message}');
      return false;
    } catch (e) {
      debugPrint('Unexpected error during disable browser monitoring: $e');
      return false;
    }
  }

  /// Check accessibility service status
  static Future<bool> isAccessibilityServiceEnabled() async {
    try {
      final result = await _methodChannel
          .invokeMethod<bool>('isAccessibilityServiceEnabled')
          .timeout(_methodTimeout);
      
      return result ?? false;
    } on TimeoutException {
      debugPrint('Accessibility service check timed out');
      return false;
    } on PlatformException catch (e) {
      debugPrint('Platform exception during accessibility service check: ${e.message}');
      return false;
    } catch (e) {
      debugPrint('Unexpected error during accessibility service check: $e');
      return false;
    }
  }

  /// Request overlay permission
  static Future<bool> requestOverlayPermission() async {
    try {
      final result = await _methodChannel
          .invokeMethod<bool>('requestOverlayPermission')
          .timeout(_methodTimeout);
      
      return result ?? false;
    } on TimeoutException {
      debugPrint('Request overlay permission timed out');
      return false;
    } on PlatformException catch (e) {
      debugPrint('Platform exception during request overlay permission: ${e.message}');
      return false;
    } catch (e) {
      debugPrint('Unexpected error during request overlay permission: $e');
      return false;
    }
  }

  /// Check if overlay permission is granted
  static Future<bool> hasOverlayPermission() async {
    try {
      final result = await _methodChannel
          .invokeMethod<bool>('hasOverlayPermission')
          .timeout(_methodTimeout);
      
      return result ?? false;
    } on TimeoutException {
      debugPrint('Overlay permission check timed out');
      return false;
    } on PlatformException catch (e) {
      debugPrint('Platform exception during overlay permission check: ${e.message}');
      return false;
    } catch (e) {
      debugPrint('Unexpected error during overlay permission check: $e');
      return false;
    }
  }
}