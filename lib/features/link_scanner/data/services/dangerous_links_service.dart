import 'package:flutter/services.dart';

/// Service để quản lý lịch sử link nguy hiểm
class DangerousLinksService {
  static const _channel = MethodChannel('shieldnet_dangerous_links');
  
  /// Lấy danh sách link nguy hiểm và thống kê
  static Future<Map<String, dynamic>?> getDangerousLinksWithStats() async {
    try {
      final result = await _channel.invokeMethod('getDangerousLinksWithStats');
      return result as Map<String, dynamic>?;
    } catch (e) {
      print('Error getting dangerous links: $e');
      return null;
    }
  }
  
  /// Xóa một link nguy hiểm
  static Future<bool> deleteDangerousLink(String linkId) async {
    try {
      await _channel.invokeMethod('deleteDangerousLink', {'linkId': linkId});
      return true;
    } catch (e) {
      print('Error deleting dangerous link: $e');
      return false;
    }
  }
  
  /// Xóa tất cả link nguy hiểm
  static Future<bool> clearAllDangerousLinks() async {
    try {
      await _channel.invokeMethod('clearAllDangerousLinks');
      return true;
    } catch (e) {
      print('Error clearing dangerous links: $e');
      return false;
    }
  }
}