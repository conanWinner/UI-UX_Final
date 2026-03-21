import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/text_scan_result.dart';

/// Text Scan Service - Calls real API at https://dgs.id.vn/api/domain/infer/content/
class TextScanService {
  static const _apiUrl = 'https://dgs.id.vn/api/domain/infer/content/';

  TextScanService();

  factory TextScanService.create() {
    return TextScanService();
  }

  /// Scan text for potential scams via real API
  Future<TextScanResult> scanText(String text) async {
    try {
      debugPrint('');
      debugPrint('┌─────────────────────────────────────────');
      debugPrint('│ [TEXT API] REQUEST');
      debugPrint('│ URL  : $_apiUrl');
      debugPrint('│ TEXT : $text');
      debugPrint('└─────────────────────────────────────────');

      final response = await http.post(
        Uri.parse(_apiUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'text': text}),
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final result = TextScanResult.fromApiResponse(json);
        debugPrint('');
        debugPrint('┌─────────────────────────────────────────');
        debugPrint('│ [TEXT API] RESPONSE');
        debugPrint('│ STATUS  : ${response.statusCode}');
        debugPrint('│ RAW     : ${response.body}');
        debugPrint('│ isSafe  : ${result.isSafe}');
        debugPrint('│ label   : ${result.label}');
        debugPrint('│ type    : ${result.apiType}');
        debugPrint('│ model   : ${result.model}');
        debugPrint('└─────────────────────────────────────────');
        return result;
      } else {
        debugPrint('│ [TEXT API] ERROR ${response.statusCode}: ${response.body}');
        throw Exception('API returned status ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      debugPrint('│ [TEXT API] EXCEPTION: $e');
      throw Exception('Failed to analyze text: $e');
    }
  }

}
