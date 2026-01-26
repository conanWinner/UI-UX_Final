import 'package:flutter/services.dart';
import '../../features/link_scanner/data/models/scanned_link.dart';

/// Service for scanning links and detecting threats
class LinkScannerService {
  static const _channel = MethodChannel('com.example.shieldnet_app/link_scanner');

  /// Check if accessibility service is enabled for link scanning
  static Future<bool> hasAccessibilityPermission() async {
    try {
      final result = await _channel.invokeMethod<bool>('hasAccessibilityPermission');
      return result ?? false;
    } catch (e) {
      return false;
    }
  }

  /// Request accessibility permission
  static Future<void> requestAccessibilityPermission() async {
    try {
      await _channel.invokeMethod('requestAccessibilityPermission');
    } catch (e) {
      rethrow;
    }
  }

  /// Enable link scanning for Google Search
  static Future<void> enableLinkScanning() async {
    try {
      await _channel.invokeMethod('enableLinkScanning');
    } catch (e) {
      rethrow;
    }
  }

  /// Disable link scanning
  static Future<void> disableLinkScanning() async {
    try {
      await _channel.invokeMethod('disableLinkScanning');
    } catch (e) {
      rethrow;
    }
  }

  /// Check if link scanning is active
  static Future<bool> isLinkScanningActive() async {
    try {
      final result = await _channel.invokeMethod<bool>('isLinkScanningActive');
      return result ?? false;
    } catch (e) {
      return false;
    }
  }

  /// Scan a single URL for threats
  static Future<ScannedLink> scanUrl(String url) async {
    final startTime = DateTime.now();
    
    try {
      final result = await _channel.invokeMethod<Map>('scanUrl', {'url': url});
      final endTime = DateTime.now();
      final scanDuration = endTime.difference(startTime);
      
      // Parse threats from strings to ThreatType enum
      final threatStrings = List<String>.from(result?['threats'] ?? []);
      final threats = threatStrings.map((threatStr) {
        return ThreatType.values.firstWhere(
          (threat) => threat.name == threatStr,
          orElse: () => ThreatType.suspiciousDomain,
        );
      }).toList();
      
      return ScannedLink(
        url: result?['url'] ?? url,
        title: result?['title'] ?? '',
        description: result?['description'] ?? '',
        status: _parseStatus(result?['status']),
        scannedAt: DateTime.now(),
        threats: threats,
        confidence: (result?['confidence'] as num?)?.toDouble() ?? 0.5,
        scanDuration: scanDuration,
        sourceApp: result?['sourceApp'] ?? 'unknown',
      );
    } catch (e) {
      final endTime = DateTime.now();
      final scanDuration = endTime.difference(startTime);
      
      // Return unknown status on error
      return ScannedLink(
        url: url,
        title: '',
        description: '',
        status: SafetyStatus.unknown,
        scannedAt: DateTime.now(),
        threats: const [],
        confidence: 0.0,
        scanDuration: scanDuration,
        sourceApp: 'unknown',
      );
    }
  }

  static SafetyStatus _parseStatus(String? status) {
    switch (status) {
      case 'safe':
        return SafetyStatus.safe;
      case 'warning':
        return SafetyStatus.warning;
      case 'dangerous':
        return SafetyStatus.dangerous;
      default:
        return SafetyStatus.unknown;
    }
  }
}
