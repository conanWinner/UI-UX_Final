import 'package:flutter/foundation.dart';
import '../models/text_scan_result.dart';

/// Text Scan Service - Currently uses mock API
/// TODO: Integrate with Custom API (http://113.160.225.173:8001/infer/) in the future
class TextScanService {
  TextScanService();

  factory TextScanService.create() {
    return TextScanService();
  }

  /// Scan text for potential scams
  /// Currently uses mock analysis
  Future<TextScanResult> scanText(String text) async {
    try {
      debugPrint('🎭 Analyzing text with mock API');
      debugPrint('📋 Text length: ${text.length} characters');

      // Simulate API delay
      await Future.delayed(const Duration(seconds: 2));

      // Mock analysis
      final result = _analyzeMockText(text);
      
      debugPrint('✅ Analysis completed: isSafe=${result.isSafe}, label=${result.label}');
      return result;

    } catch (e) {
      debugPrint('❌ Analysis error: $e');
      throw Exception('Failed to analyze text: $e');
    }
  }

  /// Mock text analysis logic
  /// TODO: Replace with Custom API call in the future
  TextScanResult _analyzeMockText(String text) {
    final lowerText = text.toLowerCase();
    
    // Dangerous keywords (Vietnamese + English)
    final dangerousKeywords = [
      'lừa đảo', 'scam', 'phishing', 'hack', 'virus', 'malware',
      'free money', 'win prize', 'click here now', 'urgent action', 'limited time offer',
      'congratulations you won', 'claim your prize', 'verify your account immediately',
      'suspicious activity', 'fake', 'fraud', 'steal your password', 'credit card info',
      'bitcoin investment', 'cryptocurrency scam', 'get rich quick scheme',
      'nhập mật khẩu', 'xác minh tài khoản', 'chuyển tiền ngay', 'kiếm tiền nhanh',
      'đầu tư bitcoin', 'lãi suất cao', 'không rủi ro', 'bảo đảm lợi nhuận'
    ];

    // Warning keywords
    final warningKeywords = [
      'promo code', 'special discount', 'flash sale', 'limited offer', 'exclusive deal',
      'register now', 'sign up today', 'download app', 'install software', 'update required',
      'click to continue', 'tap here', 'visit our website', 'check this out', 'learn more',
      'khuyến mãi', 'giảm giá', 'ưu đãi đặc biệt', 'đăng ký ngay', 'tải app',
      'cập nhật', 'bấm vào đây', 'truy cập website', 'tìm hiểu thêm'
    ];

    // Safe indicators
    final safeKeywords = [
      'google.com', 'facebook.com', 'youtube.com', 'wikipedia.org', 'github.com',
      'stackoverflow.com', 'microsoft.com', 'apple.com', 'amazon.com',
      'news', 'article', 'tutorial', 'guide', 'documentation',
      'tin tức', 'bài viết', 'hướng dẫn', 'tài liệu'
    ];

    // Check for dangerous content
    final foundDangerous = dangerousKeywords.where((keyword) => 
      lowerText.contains(keyword)).toList();
    
    if (foundDangerous.isNotEmpty) {
      return TextScanResult(
        isSafe: false,
        label: 'NGUY HIỂM - Phát hiện lừa đảo',
        evidence: [
          'Phát hiện từ khóa nguy hiểm: "${foundDangerous.first}"',
          'Nội dung có dấu hiệu lừa đảo rõ ràng',
          'Có thể là trang web giả mạo hoặc phishing',
          'Link có thể chứa malware hoặc virus',
          'Yêu cầu thông tin cá nhân đáng ngờ'
        ],
        recommendation: [
          '🚫 KHÔNG click vào bất kỳ link nào',
          '🚫 KHÔNG nhập thông tin cá nhân',
          '📢 Báo cáo nội dung này cho admin',
          '🏃‍♂️ Thoát khỏi trang web ngay lập tức',
          '🛡️ Chạy antivirus để kiểm tra thiết bị'
        ],
      );
    }

    // Check for warning content
    final foundWarning = warningKeywords.where((keyword) => 
      lowerText.contains(keyword)).toList();
    
    if (foundWarning.isNotEmpty) {
      return TextScanResult(
        isSafe: false,
        label: 'CẢNH BÁO - Cần thận trọng',
        evidence: [
          'Phát hiện từ khóa cần chú ý: "${foundWarning.first}"',
          'Nội dung có tính chất quảng cáo mạnh',
          'Có thể là chiêu trò marketing lôi kéo',
          'Yêu cầu hành động gấp rút đáng ngờ',
          'Cần xác minh độ tin cậy của nguồn'
        ],
        recommendation: [
          '🔍 Kiểm tra kỹ nguồn gốc trước khi click',
          '🌐 Xác minh độ tin cậy của website',
          '📋 Đọc kỹ điều khoản sử dụng',
          '⏰ Không vội vàng, cân nhắc kỹ',
          '🤔 Hỏi ý kiến người có kinh nghiệm'
        ],
      );
    }

    // Check for safe indicators
    final foundSafe = safeKeywords.where((keyword) => 
      lowerText.contains(keyword)).toList();

    if (foundSafe.isNotEmpty) {
      return TextScanResult(
        isSafe: true,
        label: 'AN TOÀN - Website uy tín',
        evidence: [
          'Phát hiện domain uy tín: "${foundSafe.first}"',
          'Thuộc danh sách website được tin cậy',
          'Không có dấu hiệu lừa đảo',
          'Nội dung có vẻ hợp pháp và an toàn',
          'Không yêu cầu thông tin nhạy cảm'
        ],
        recommendation: [
          '✅ Website này có vẻ an toàn',
          '🔒 Vẫn nên kiểm tra URL cẩn thận',
          '👀 Chú ý các popup hoặc quảng cáo',
          '🛡️ Sử dụng bình thường nhưng thận trọng',
          '📱 Cập nhật trình duyệt để bảo mật tốt hơn'
        ],
      );
    }

    // Default safe for normal content
    return TextScanResult(
      isSafe: true,
      label: 'AN TOÀN - Không phát hiện rủi ro',
      evidence: [
        'Không phát hiện từ khóa nguy hiểm',
        'Nội dung có vẻ bình thường và hợp lý',
        'Không có dấu hiệu lừa đảo rõ ràng',
        'Text không chứa link đáng ngờ',
        'Không yêu cầu thông tin cá nhân'
      ],
      recommendation: [
        '✅ Nội dung này có vẻ an toàn',
        '🔍 Vẫn nên thận trọng với link lạ',
        '🌐 Kiểm tra URL trước khi truy cập',
        '📱 Tiếp tục sử dụng bình thường',
        '🛡️ Luôn cập nhật phần mềm bảo mật'
      ],
    );
  }
}
