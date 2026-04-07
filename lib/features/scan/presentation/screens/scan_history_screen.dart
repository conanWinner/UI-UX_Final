import 'package:flutter/material.dart';
import '../../../../app/theme/typography.dart';
import '../../../ui_hub/ui_theme.dart';
import 'scan_result_safe_screen.dart';
import 'scan_result_violation_screen.dart';

class ScanHistoryScreen extends StatefulWidget {
  const ScanHistoryScreen({super.key});
  @override
  State<ScanHistoryScreen> createState() => _ScanHistoryScreenState();
}

class _ScanHistoryScreenState extends State<ScanHistoryScreen> {
  String _filter = 'all';

  final _history = [
    {'domain': 'fabet.com', 'result': 1, 'type': 'Cờ bạc', 'time': '10:30 - 07/04/2026'},
    {'domain': 'google.com', 'result': 0, 'type': 'Tìm kiếm', 'time': '09:15 - 07/04/2026'},
    {'domain': 'vnexpress.net', 'result': 21, 'type': 'Báo chí', 'time': '08:00 - 07/04/2026'},
    {'domain': 'shopee.vn', 'result': 0, 'type': 'TMĐT', 'time': '22:30 - 06/04/2026'},
    {'domain': 'casino88.net', 'result': 1, 'type': 'Cờ bạc', 'time': '20:00 - 06/04/2026'},
    {'domain': 'youtube.com', 'result': 0, 'type': 'Giải trí', 'time': '18:45 - 06/04/2026'},
  ];

  List get _filtered {
    if (_filter == 'safe') return _history.where((h) => h['result'] == 0).toList();
    if (_filter == 'violation') return _history.where((h) => h['result'] != 0).toList();
    return _history;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: UiTheme.appBar(context, 'Lịch sử quét',
        actions: [IconButton(icon: Icon(Icons.delete_outline_rounded, color: UiTheme.textSecondary), onPressed: () {})]),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            _chip('Tất cả', 'all'),
            const SizedBox(width: 8),
            _chip('An toàn', 'safe'),
            const SizedBox(width: 8),
            _chip('Vi phạm', 'violation'),
          ]),
        ),
        Expanded(
          child: _filtered.isEmpty
            ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.history_rounded, color: UiTheme.textHint, size: 56),
                const SizedBox(height: 12),
                Text('Chưa có lịch sử', style: AppTypography.bodyMedium.copyWith(color: UiTheme.textSecondary)),
              ]))
            : ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _filtered.length,
                itemBuilder: (_, i) {
                  final h = _filtered[i];
                  final isSafe = h['result'] == 0;
                  final isWarn = h['result'] == 21;
                  final color = isSafe ? UiTheme.success : (isWarn ? UiTheme.warning : UiTheme.danger);
                  return GestureDetector(
                    onTap: () => Navigator.push(context, MaterialPageRoute(
                      builder: (_) => isSafe ? const ScanResultSafeScreen() : const ScanResultViolationScreen())),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(14),
                      decoration: UiTheme.sectionDecoration,
                      child: Row(children: [
                        Container(
                          width: 36, height: 36,
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(isSafe ? Icons.check_circle_rounded : Icons.warning_amber_rounded,
                            color: color, size: 18),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('${h['domain']}', style: AppTypography.labelLarge.copyWith(color: UiTheme.textPrimary)),
                          Text('${h['type']} • ${h['time']}',
                            style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary)),
                        ])),
                        Icon(Icons.arrow_forward_ios, color: UiTheme.textHint, size: 12),
                      ]),
                    ),
                  );
                },
              ),
        ),
      ]),
    );
  }

  Widget _chip(String label, String value) {
    final active = _filter == value;
    return GestureDetector(
      onTap: () => setState(() => _filter = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: active ? UiTheme.primary : UiTheme.bgCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: active ? UiTheme.primary : UiTheme.border),
        ),
        child: Text(label, style: AppTypography.labelMedium.copyWith(
          color: active ? Colors.white : UiTheme.textSecondary)),
      ),
    );
  }
}
