import 'package:flutter/services.dart';

/// Service để quản lý Link Interceptor - ngăn chặn link nguy hiểm khi click
class LinkInterceptorService {
  static const _channel = MethodChannel('shieldnet_link_interceptor');
  
  /// Kiểm tra xem Link Interceptor có được bật không
  static Future<bool> isLinkInterceptorEnabled() async {
    try {
      final result = await _channel.invokeMethod('isLinkInterceptorEnabled');
      return result as bool? ?? false;
    } catch (e) {
      print('Error checking link interceptor status: $e');
      return false;
    }
  }
  
  /// Yêu cầu quyền Accessibility
  static Future<void> requestAccessibilityPermission() async {
    try {
      await _channel.invokeMethod('requestAccessibilityPermission');
    } catch (e) {
      print('Error requesting accessibility permission: $e');
    }
  }
  
  /// Bật Link Interceptor
  static Future<void> enableLinkInterceptor() async {
    try {
      await _channel.invokeMethod('enableLinkInterceptor');
    } catch (e) {
      print('Error enabling link interceptor: $e');
    }
  }
  
  /// Tắt Link Interceptor
  static Future<void> disableLinkInterceptor() async {
    try {
      await _channel.invokeMethod('disableLinkInterceptor');
    } catch (e) {
      print('Error disabling link interceptor: $e');
    }
  }
  
  /// Test Link Interceptor
  static Future<Map<String, dynamic>?> testLinkInterceptor({String? url}) async {
    try {
      final result = await _channel.invokeMethod('testLinkInterceptor', {
        'url': url ?? 'http://phishing-bank-site.tk'
      });
      return result as Map<String, dynamic>?;
    } catch (e) {
      print('Error testing link interceptor: $e');
      return null;
    }
  }
}