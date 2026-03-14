import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data/services/security_analyzer.dart';
import '../../data/services/safe_browsing_client.dart';
import '../../../home/data/models/text_scan_result.dart';
import '../widgets/bubble_scan_warning_dialog.dart';

/// Called when ScanResultActivity reuses the main Flutter engine.
/// Pushes the scan dialog on top of whatever is currently showing,
/// then closes the host activity when the user dismisses it.
class ScanResultScreen extends StatefulWidget {
  const ScanResultScreen({super.key});

  @override
  State<ScanResultScreen> createState() => _ScanResultScreenState();
}

class _ScanResultScreenState extends State<ScanResultScreen> {
  static const _channel = MethodChannel('shieldnet_scan_result_activity');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadAndShow());
  }

  Future<void> _loadAndShow() async {
    try {
      final raw = await _channel.invokeMethod<Map>('getScanData');
      if (raw == null || !mounted) return;

      final data = Map<String, dynamic>.from(raw);
      final textScanned = data['textScanned'] as bool? ?? false;
      final textLabel   = data['textLabel']  as String? ?? '';
      final textType    = data['textType']   as int?    ?? -1;
      final textModel   = data['textModel']  as String? ?? '';
      final urlJson     = data['urlResultsJson'] as String? ?? '';

      // Build TextScanResult
      TextScanResult? textResult;
      if (textScanned) {
        final isSafe = textLabel != 'NGUY HIỂM' && textLabel != 'NGUY HIEM';
        textResult = TextScanResult(
          label: isSafe ? 'SAFE' : 'DANGEROUS',
          isSafe: isSafe,
          evidence: [],
          recommendation: [],
          apiType: textType >= 0 ? textType : null,
          model: textModel.isNotEmpty ? textModel : null,
        );
      }

      // Build ThreatInfo list
      final urlThreats = <ThreatInfo>[];
      if (urlJson.isNotEmpty) {
        final arr = jsonDecode(urlJson) as List<dynamic>;
        for (final item in arr) {
          final m = Map<String, dynamic>.from(item as Map);
          final levelStr = m['level'] as String? ?? 'safe';
          final level = ThreatLevel.values.firstWhere(
            (l) => l.name == levelStr, orElse: () => ThreatLevel.safe,
          );
          urlThreats.add(ThreatInfo(
            url: m['url'] as String? ?? '',
            level: level,
            source: ThreatSource.safeBrowsingApi,
            description: m['typeDomain'] as String? ?? '',
            confidence: (m['confidence'] as num?)?.toDouble() ?? 0.9,
            timestamp: DateTime.now(),
            apiResult: m['apiResult'] as int?,
            typeDomain: m['typeDomain'] as String?,
            notes: (m['notes'] as List<dynamic>?)?.cast<String>() ?? [],
          ));
        }
      }

      if (!mounted) return;

      // Show dialog on top of current screen (home/zalo/chrome - doesn't matter)
      await BubbleScanWarningDialog.show(
        context,
        urlThreats: urlThreats,
        textResult: textResult,
      );

      // Close the host activity after dialog dismissed
      if (mounted) await _channel.invokeMethod('close');
    } catch (e) {
      debugPrint('ScanResultScreen error: $e');
      try { await _channel.invokeMethod('close'); } catch (_) {}
    }
  }

  @override
  Widget build(BuildContext context) {
    // Fully transparent background - only the dialog overlay is visible
    return const Scaffold(
      backgroundColor: Colors.transparent,
      body: SizedBox.shrink(),
    );
  }
}
