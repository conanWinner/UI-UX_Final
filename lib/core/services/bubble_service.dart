import 'package:flutter/services.dart';

class BubbleService {
  static const _channel = MethodChannel('shieldnet_bubble');
  static const _appMonitorChannel = MethodChannel('com.vku.shieldnet/app_monitor');

  /// Sync protected apps to Android native SharedPreferences
  /// This is necessary because Flutter SharedPreferences and Android native SharedPreferences are different
  static Future<void> setProtectedApps(List<String> apps) async {
    try {
      await _appMonitorChannel.invokeMethod('setProtectedApps', {'apps': apps});
    } catch (e) {
      // Silently fail if channel not available
    }
  }

  static Future<bool> hasOverlayPermission() async {
    try {
      final result = await _channel.invokeMethod<bool>('hasOverlayPermission');
      return result ?? false;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> hasUsageStatsPermission() async {
    try {
      final result = await _channel.invokeMethod<bool>('hasUsageStatsPermission');
      return result ?? false;
    } catch (e) {
      return false;
    }
  }

  static Future<void> requestOverlayPermission() async {
    try {
      await _channel.invokeMethod('requestOverlayPermission');
    } catch (e) {
      // ignore
    }
  }

  static Future<void> requestUsageStatsPermission() async {
    try {
      await _channel.invokeMethod('requestUsageStatsPermission');
    } catch (e) {
      // ignore
    }
  }

  static Future<void> startBubble() async {
    try {
      await _channel.invokeMethod('startBubble');
    } catch (e) {
      // ignore
    }
  }

  static Future<void> stopBubble() async {
    try {
      await _channel.invokeMethod('stopBubble');
    } catch (e) {
      // ignore
    }
  }

  static Future<bool> isBubbleRunning() async {
    try {
      final result = await _channel.invokeMethod<bool>('isBubbleRunning');
      return result ?? false;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> hasNotificationPermission() async {
    try {
      final result = await _channel.invokeMethod<bool>('hasNotificationPermission');
      return result ?? false;
    } catch (e) {
      return false;
    }
  }

  static Future<void> requestNotificationPermission() async {
    try {
      await _channel.invokeMethod('requestNotificationPermission');
    } catch (e) {
      // ignore
    }
  }

  static Future<void> openAppNotificationSettings() async {
    try {
      await _channel.invokeMethod('openAppNotificationSettings');
    } catch (e) {
      // ignore
    }
  }

  static Future<void> openAppSettings() async {
    try {
      await _channel.invokeMethod('openAppSettings');
    } catch (e) {
      // ignore
    }
  }

  static Future<void> openOverlaySettings() async {
    try {
      await _channel.invokeMethod('openOverlaySettings');
    } catch (e) {
      // ignore
    }
  }

  static Future<void> openUsageAccessSettings() async {
    try {
      await _channel.invokeMethod('openUsageAccessSettings');
    } catch (e) {
      // ignore
    }
  }

  /// Request a screen capture via MediaProjection.
  /// Returns a map with `success: bool` and `imageBytes: Uint8List` on success.
  static Future<Map<String, dynamic>> startOcrScan() async {
    final raw = await _channel.invokeMethod<Map>('startOcrScan');
    return raw != null ? Map<String, dynamic>.from(raw) : {'success': false};
  }

  /// Run OCR on the previously captured screenshot within the given crop rect.
  /// Returns a map with `success`, `rawText`, `cleanText`, `urls`, `error`.
  static Future<Map<String, dynamic>> performOcr({
    required int x,
    required int y,
    required int width,
    required int height,
  }) async {
    final raw = await _channel.invokeMethod<Map>('performOcr', {
      'x': x,
      'y': y,
      'width': width,
      'height': height,
    });
    return raw != null ? Map<String, dynamic>.from(raw) : {'success': false};
  }
}
