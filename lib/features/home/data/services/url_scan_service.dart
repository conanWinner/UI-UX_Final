import 'package:flutter/foundation.dart';
import '../models/url_scan_result.dart';
import '../../../bubble_protection/data/services/safe_browsing_client.dart' as sb_client;

/// URL Scan Service - Uses Custom API only
class UrlScanService {
  final sb_client.SafeBrowsingClient _safeBrowsingClient;

  UrlScanService() : _safeBrowsingClient = sb_client.SafeBrowsingClient.instance {
    _safeBrowsingClient.initialize();
  }

  /// Factory constructor
  factory UrlScanService.create() {
    return UrlScanService();
  }

  /// Validate URL format
  static bool isValidUrl(String url) {
    if (url.trim().isEmpty) return false;
    
    try {
      final uri = Uri.parse(url);
      // Must have scheme (http/https) and host
      return (uri.scheme == 'http' || uri.scheme == 'https') && 
             uri.host.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  /// Normalize URL (add https:// if missing)
  static String normalizeUrl(String url) {
    url = url.trim();
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      url = 'https://$url';
    }
    return url;
  }

  /// Scan a URL using Custom API only
  Future<UrlScanResult> scanUrl(String url) async {
    try {
      // Normalize and validate URL
      url = normalizeUrl(url);
      if (!isValidUrl(url)) {
        throw Exception('Invalid URL format');
      }

      debugPrint('📤 Starting URL scan with Custom API: $url');

      // Call Custom API
      final safeBrowsingResult = await _safeBrowsingClient.checkUrl(url);
      
      debugPrint('✅ Custom API result: ${safeBrowsingResult.threatLevel}');
      debugPrint('📝 Description: ${safeBrowsingResult.description}');

      // Create result from SafeBrowsing
      final result = UrlScanResult.fromSafeBrowsing(url, safeBrowsingResult);
      
      debugPrint('✅ Scan completed: isSafe=${result.isSafe}, score=${result.riskScore}');
      return result;

    } catch (e) {
      debugPrint('❌ Scan error: $e');
      throw Exception('Failed to scan URL: $e');
    }
  }

  /// Batch scan multiple URLs
  Future<List<UrlScanResult>> scanUrls(List<String> urls) async {
    final results = <UrlScanResult>[];
    
    for (final url in urls) {
      try {
        final result = await scanUrl(url);
        results.add(result);
      } catch (e) {
        debugPrint('⚠️ Failed to scan $url: $e');
      }
    }
    
    return results;
  }
}
