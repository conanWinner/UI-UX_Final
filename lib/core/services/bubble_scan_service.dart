import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../features/home/data/services/text_scan_service.dart';
import '../../features/home/data/models/text_scan_result.dart';
import '../../features/home/data/models/url_scan_result.dart';
import '../../features/home/data/services/url_scan_history_service.dart';
import '../../features/bubble_protection/data/services/safe_browsing_client.dart';
import '../../features/bubble_protection/data/services/security_analyzer.dart';
import '../../features/history/data/services/text_scan_history_service.dart';

/// Service to handle bubble scan events from native Android
class BubbleScanService {
  static const _channel = MethodChannel('shieldnet_bubble');
  static GlobalKey<NavigatorState>? _navigatorKey;

  // Prevent spam/concurrent scans
  static bool _isScanning = false;

  // Handler setup flag
  static bool _handlerSetup = false;

  /// Initialize the service with navigator key
  static void initialize(GlobalKey<NavigatorState> navigatorKey) {
    _navigatorKey = navigatorKey;
    if (!_handlerSetup) {
      _setupMethodCallHandler();
    }
  }

  /// Setup method call handler to receive events from native (can be called early)
  static void setupHandler() {
    if (_handlerSetup) return;
    _setupMethodCallHandler();
  }

  /// Setup method call handler to receive events from native
  static void _setupMethodCallHandler() {
    debugPrint('🔧 Setting up BubbleScanService method call handler');
    
    _channel.setMethodCallHandler((call) async {
      debugPrint('📞 BubbleScanService received: ${call.method}');
      
      if (call.method == 'onTextScanned') {
        final payload = call.arguments as String?;
        debugPrint('   Payload length: ${payload?.length ?? 0}');
        if (payload != null && payload.isNotEmpty) {
          await _handlePayload(payload);
        }
      }
    });
    _handlerSetup = true;
    debugPrint('✅ BubbleScanService handler ready');
  }

  /// Get current context from navigator key (internal use)
  static BuildContext? get _context => _navigatorKey?.currentContext;

  /// Public getter for navigator context (used by BubbleController)
  static BuildContext? get navigatorContext => _navigatorKey?.currentContext;

  /// Handle payload from Kotlin - can be JSON (new format) or plain text (legacy)
  static Future<void> _handlePayload(String payload) async {
    if (_isScanning) {
      debugPrint('⚠️ Scan already in progress, ignoring.');
      return;
    }

    // NOTE: không check context ở đây - API calls không cần context
    // Context chỉ cần khi show dialog, sẽ check sau

    try {
      _isScanning = true;

      Map<String, dynamic>? jsonPayload;
      try {
        jsonPayload = jsonDecode(payload) as Map<String, dynamic>;
      } catch (_) {
        jsonPayload = null;
      }

      if (jsonPayload != null) {
        final scanType = jsonPayload['scanType'] as String? ?? 'text_only';
        final urls = (jsonPayload['urls'] as List?)?.cast<String>() ?? [];
        final fullText = jsonPayload['fullText'] as String? ?? '';
        final textWithoutLinks = jsonPayload['textWithoutLinks'] as String? ?? '';

        debugPrint('');
        debugPrint('╔═════════════════════════════════════════');
        debugPrint('║ [SCAN START] scanType: $scanType');
        debugPrint('║ urls (${urls.length}): $urls');
        debugPrint('║ text: ${textWithoutLinks.length > 100 ? '${textWithoutLinks.substring(0, 100)}...' : textWithoutLinks}');
        debugPrint('╚═════════════════════════════════════════');

        await _handleScanCase(scanType, urls, fullText, textWithoutLinks);
      } else {
        await _handleScanCase('text_only', [], payload, payload);
      }
    } catch (e) {
      debugPrint('❌ Error in bubble scan: $e');
    } finally {
      // Đảm bảo luôn release dù có exception
      if (_isScanning) {
        _isScanning = false;
        debugPrint('🔓 Scan lock released (finally)');
      }
    }
  }

  /// Handle 3 scan cases — scans APIs then shows Flutter dialog
  static Future<void> _handleScanCase(
    String scanType,
    List<String> urls,
    String fullText,
    String textWithoutLinks,
  ) async {
    TextScanResult? textResult;
    final urlThreats = <ThreatInfo>[];

    // ─── Run scans in parallel ───
    final List<Future<void>> tasks = [];

    // Text scan task
    if (scanType == 'text_only' || scanType == 'links_and_text') {
      final textToScan = textWithoutLinks.isNotEmpty ? textWithoutLinks : fullText;
      if (textToScan.trim().length >= 10) {
        tasks.add(() async {
          try {
            textResult = await TextScanService.create().scanText(textToScan);
          } catch (e) {
            debugPrint('┌─── [TEXT API] ERROR ───');
            debugPrint('│ $e');
            debugPrint('└───────────────────────');
          }
        }());
      }
    }

    // URL scan task
    if ((scanType == 'links_only' || scanType == 'links_and_text') && urls.isNotEmpty) {
      tasks.add(() async {
        final client = DomainScanService.instance;
        await client.initialize();
        for (final url in urls) {
          try {
            debugPrint('');
            debugPrint('┌─── [URL API] REQUEST ───');
            debugPrint('│ URL: $url');

            final result = await client.checkUrl(url);

            urlThreats.add(ThreatInfo(
              url: result.url,
              level: result.threatLevel,
              source: ThreatSource.safeBrowsingApi,
              description: result.description,
              confidence: result.confidence,
              timestamp: result.timestamp,
              apiResult: result.apiResult,
              typeDomain: result.typeDomain,
              notes: result.notes,
            ));

            debugPrint('│ ✅ RESPONSE:');
            debugPrint('│   Level      : ${result.threatLevel.name}');
            debugPrint('│   Confidence : ${result.confidence}');
            debugPrint('│   Description: ${result.description}');
            debugPrint('└──────────────────────────');
          } catch (e) {
            debugPrint('│ ❌ ERROR: $e');
            debugPrint('└──────────────────────────');
          }
        }
      }());
    }

    await Future.wait(tasks);

    // ─── Summary ───
    final dangerousUrls = urlThreats.where((r) => r.isDangerous).toList();
    final warningUrls = urlThreats.where((r) => r.isWarning).toList();
    final safeUrls = urlThreats.where((r) => r.isSafe).toList();
    final hasDangerousUrl = dangerousUrls.isNotEmpty;
    final hasWarningUrl = warningUrls.isNotEmpty;
    final hasDangerousText = textResult != null && !textResult!.isSafe;

    debugPrint('');
    debugPrint('╔══════════════════════════════════════════');
    debugPrint('║ [SCAN] KẾT QUẢ TỔNG HỢP');
    debugPrint('║──────────────────────────────────────────');
    if (urlThreats.isNotEmpty) {
      debugPrint('║ 🔗 URL: ${safeUrls.length} safe, ${warningUrls.length} warning, ${dangerousUrls.length} dangerous');
    } else {
      debugPrint('║ 🔗 URL: không có');
    }
    if (textResult != null) {
      debugPrint('║ 📝 TEXT: ${textResult!.isSafe ? "✅ An toàn" : "🚨 ${textResult!.label}"}');
    } else {
      debugPrint('║ 📝 TEXT: không quét');
    }
    debugPrint('║──────────────────────────────────────────');
    debugPrint('║ ➡️  VERDICT: ${(hasDangerousUrl || hasWarningUrl || hasDangerousText) ? "⚠️ CÓ MỐI ĐE DỌA" : "✅ AN TOÀN"}');
    debugPrint('╚══════════════════════════════════════════');

    // ─── Show Flutter dialog (new premium UI) ───
    final hasAnyThreat = hasDangerousUrl || hasWarningUrl || hasDangerousText;
    final threatUrlsOnly = urlThreats.where((r) => !r.isSafe).toList();

    // ─── Lưu lịch sử nếu nguy hiểm ───
    if (hasDangerousText && textResult != null) {
      final textToScan = textWithoutLinks.isNotEmpty ? textWithoutLinks : fullText;
      await TextScanHistoryService.instance.add(TextScanHistoryItem(
        text: textToScan,
        type: textResult!.apiType ?? 0,
        model: textResult!.model ?? '',
        scannedAt: DateTime.now(),
      ));
    }
    if ((hasDangerousUrl || hasWarningUrl) && urlThreats.isNotEmpty) {
      final historyService = UrlScanHistoryService.instance;
      await historyService.initialize();
      for (final t in urlThreats.where((u) => !u.isSafe)) {
        await historyService.addToHistory(
          UrlScanResult(
            url: t.url,
            isSafe: false,
            riskScore: t.isDangerous ? 95 : 60,
            description: t.description,
            safeBrowsingResult: SafeBrowsingResult(
              url: t.url,
              threatLevel: t.level,
              threatTypes: const [],
              confidence: t.confidence,
              source: 'bubble',
              description: t.description,
              timestamp: t.timestamp,
              apiResult: t.apiResult,
              typeDomain: t.typeDomain,
              notes: t.notes,
            ),
            scannedAt: DateTime.now(),
          ),
        );
      }
    }

    // Always send result back to Kotlin to unlock scanning + dismiss notification
    // Truyền đầy đủ data để Kotlin hiển thị popup chi tiết
    await _sendResultToKotlin(
      isSafe: !hasAnyThreat,
      label: hasAnyThreat ? 'NGUY HIỂM' : 'AN TOÀN',
      evidence: [],
      recommendation: [],
      urlResults: urlThreats.map((t) => {
        'url': t.url,
        'level': t.level.name,
        'confidence': t.confidence,
        'typeDomain': t.typeDomain ?? '',
        'apiResult': t.apiResult ?? 0,
        'notes': t.notes,
      }).toList(),
      textLabel: textResult?.isSafe == false ? 'NGUY HIỂM' : (textResult != null ? 'AN TOÀN' : ''),
      textType: textResult?.apiType ?? -1,
      textModel: textResult?.model ?? '',
      textScanned: textResult != null,
    );

    // Release lock TRƯỚC khi show dialog - cho phép scan tiếp trong khi dialog đang mở
    _isScanning = false;
    debugPrint('🔓 Scan lock released (before dialog)');
    // Dialog được show bởi ScanResultActivity (native launch) - không show ở đây
  }

  /// Send scan result back to Kotlin to unlock scanning and dismiss notification
  static Future<void> _sendResultToKotlin({
    required bool isSafe,
    required String label,
    required List<String> evidence,
    required List<String> recommendation,
    int? apiType,
    String? model,
    List<Map<String, dynamic>>? urlResults,
    String? textLabel,
    int? textType,
    String? textModel,
    bool? textScanned,
  }) async {
    try {
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      debugPrint('📤 Sending scan result to Kotlin...');
      debugPrint('   isSafe: $isSafe');
      debugPrint('   label: $label');
      debugPrint('   textScanned: $textScanned');
      debugPrint('   urlResults: ${urlResults?.length ?? 0} items');
      
      await _channel.invokeMethod('showScanResult', {
        'isSafe': isSafe,
        'label': label,
        'evidence': evidence,
        'recommendation': recommendation,
        if (apiType != null) 'apiType': apiType,
        if (model != null) 'model': model,
        if (urlResults != null) 'urlResults': urlResults,
        if (textLabel != null) 'textLabel': textLabel,
        if (textType != null) 'textType': textType,
        if (textModel != null) 'textModel': textModel,
        if (textScanned != null) 'textScanned': textScanned,
      });
      debugPrint('✅ Scan result sent to Kotlin');
    } catch (e) {
      debugPrint('❌ Error sending result to Kotlin: $e');
    }
  }

  /// Show error message
  static void _showErrorSnackBar(String message) {
    final context = _context;
    if (context == null || !context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  /// Dispose the service
  static void dispose() {
    _navigatorKey = null;
    _isScanning = false;
  }
}
