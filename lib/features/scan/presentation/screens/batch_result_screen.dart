import 'package:flutter/material.dart';
import '../../../../app/theme/typography.dart';
import '../../../ui_hub/ui_theme.dart';

class BatchResultScreen extends StatelessWidget {
  const BatchResultScreen({super.key});

  static final _results = [
    {'domain': 'google.com', 'result': 0, 'type': 'Tìm kiếm'},
    {'domain': 'fabet.com', 'result': 1, 'type': 'Cờ bạc'},
    {'domain': 'shopee.vn', 'result': 0, 'type': 'TMĐT'},
    {'domain': 'casino88.net', 'result': 1, 'type': 'Cờ bạc'},
    {'domain': 'vnexpress.net', 'result': 21, 'type': 'Báo chí'},
  ];

  @override
  Widget build(BuildContext context) {
    final safe = _results.where((r) => r['result'] == 0).length;
    final violation = _results.where((r) => r['result'] == 1).length;
    final warning = _results.where((r) => r['result'] == 21).length;

    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: UiTheme.appBar(context, 'Kết quả batch',
        actions: [IconButton(icon: Icon(Icons.download_rounded, color: UiTheme.primary), onPressed: () {})]),
      body: Column(children: [
        // Summary
        Container(
          color: UiTheme.bgCard,
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            Expanded(child: _summaryBox('Tổng', '${_results.length}', UiTheme.primary)),
            Expanded(child: _summaryBox('An toàn', '$safe', UiTheme.success)),
            Expanded(child: _summaryBox('Vi phạm', '$violation', UiTheme.danger)),
            Expanded(child: _summaryBox('Cảnh báo', '$warning', UiTheme.warning)),
          ]),
        ),
        Divider(height: 1, color: UiTheme.border),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _results.length,
            itemBuilder: (_, i) {
              final r = _results[i];
              final isSafe = r['result'] == 0;
              final isWarn = r['result'] == 21;
              final color = isSafe ? UiTheme.success : (isWarn ? UiTheme.warning : UiTheme.danger);
              final label = isSafe ? 'An toàn' : (isWarn ? 'Cảnh báo' : 'Vi phạm');
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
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
                    Text('${r['domain']}', style: AppTypography.labelLarge.copyWith(color: UiTheme.textPrimary)),
                    Text('${r['type']}', style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary)),
                  ])),
                  UiTheme.badge(label, color),
                ]),
              );
            },
          ),
        ),
      ]),
    );
  }

  Widget _summaryBox(String label, String value, Color color) => Column(children: [
    Text(value, style: AppTypography.h3.copyWith(color: color)),
    Text(label, style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary)),
  ]);
}
