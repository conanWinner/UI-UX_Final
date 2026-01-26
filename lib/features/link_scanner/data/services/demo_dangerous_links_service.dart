import 'package:flutter/services.dart';

/// Service để tạo dữ liệu demo cho dangerous links
class DemoDangerousLinksService {
  static const _channel = MethodChannel('shieldnet_dangerous_links');
  
  /// Tạo dữ liệu demo cho dangerous links
  static Future<void> createDemoData() async {
    try {
      // Tạo nhiều link nguy hiểm mẫu hơn (bao gồm cả link thực tế)
      final demoLinks = [
        // Link lừa đảo ngân hàng
        {
          'url': 'http://phishing-bank-site.tk',
          'context': 'Trang giả mạo ngân hàng',
          'riskLevel': 'dangerous',
          'reason': 'Phát hiện dấu hiệu lừa đảo ngân hàng',
        },
        {
          'url': 'https://free-money-scam.ml',
          'context': 'Quảng cáo tiền miễn phí',
          'riskLevel': 'dangerous',
          'reason': 'Lừa đảo tài chính',
        },
        {
          'url': 'http://insecure-shopping.com',
          'context': 'Trang mua sắm không bảo mật',
          'riskLevel': 'warning',
          'reason': 'Kết nối không bảo mật (HTTP)',
        },
        {
          'url': 'https://suspicious-download.ga',
          'context': 'Trang tải file đáng ngờ',
          'riskLevel': 'dangerous',
          'reason': 'Có thể chứa mã độc',
        },
        {
          'url': 'http://fake-news-site.tk',
          'context': 'Trang tin tức giả',
          'riskLevel': 'warning',
          'reason': 'Nội dung không đáng tin cậy',
        },
        // Thêm các link phổ biến có thể nguy hiểm
        {
          'url': 'bit.ly/free-iphone',
          'context': 'Link rút gọn đáng ngờ',
          'riskLevel': 'warning',
          'reason': 'URL rút gọn không rõ đích đến',
        },
        {
          'url': 'tinyurl.com/win-money',
          'context': 'Link rút gọn lừa đảo',
          'riskLevel': 'dangerous',
          'reason': 'Lừa đảo qua URL rút gọn',
        },
        {
          'url': 'facebook-security.tk',
          'context': 'Giả mạo Facebook',
          'riskLevel': 'dangerous',
          'reason': 'Trang giả mạo mạng xã hội',
        },
        {
          'url': 'google-verify.ml',
          'context': 'Giả mạo Google',
          'riskLevel': 'dangerous',
          'reason': 'Trang giả mạo Google',
        },
        {
          'url': 'zalo-gift.ga',
          'context': 'Giả mạo Zalo quà tặng',
          'riskLevel': 'dangerous',
          'reason': 'Lừa đảo qua Zalo giả',
        },
      ];
      
      // Gọi method channel để lưu vào database
      for (final link in demoLinks) {
        await _saveDemoLink(link);
      }
      
      print('✅ Demo dangerous links created successfully (${demoLinks.length} links)');
      
    } catch (e) {
      print('❌ Error creating demo data: $e');
    }
  }
  
  static Future<void> _saveDemoLink(Map<String, String> linkData) async {
    try {
      // Tạo mock scan result để lưu vào database
      await _channel.invokeMethod('saveDemoLink', linkData);
    } catch (e) {
      print('Error saving demo link: $e');
    }
  }
}