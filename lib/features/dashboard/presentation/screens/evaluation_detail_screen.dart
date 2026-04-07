import 'package:flutter/material.dart';
import '../../../../app/theme/typography.dart';
import '../../../ui_hub/ui_theme.dart';
import '../../mock/dashboard_mock.dart';

class EvaluationDetailScreen extends StatelessWidget {
  const EvaluationDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final data = DashboardMock.scanResult;
    final isViolation = data['result'] == 1;
    final color = isViolation ? UiTheme.danger : UiTheme.success;

    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: UiTheme.appBar(context, 'Chi tiết đánh giá',
        actions: [IconButton(icon: Icon(Icons.share_outlined, color: UiTheme.textSecondary), onPressed: () {})]),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Result banner
          Container(
            width: double.infinity, padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: color.withValues(alpha: 0.2)),
            ),
            child: Column(children: [
              Container(
                width: 64, height: 64,
                decoration: BoxDecoration(color: color.withValues(alpha: 0.12), shape: BoxShape.circle),
                child: Icon(isViolation ? Icons.dangerous_rounded : Icons.verified_user_rounded,
                  color: color, size: 36),
              ),
              const SizedBox(height: 12),
              Text('${data['domain']}', style: AppTypography.h3.copyWith(color: UiTheme.textPrimary)),
              const SizedBox(height: 8),
              UiTheme.badge(isViolation ? '⚠️ VI PHẠM' : '✅ AN TOÀN', color),
              const SizedBox(height: 6),
              Text('${data['typeDomain']}',
                style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary)),
            ]),
          ),
          const SizedBox(height: 16),

          _section('Thông tin kỹ thuật', [
            _row('Mô hình', '${data['modelUsed']}'),
            _div(),
            _row('Cập nhật', '${data['lastUpdate']}'),
            _div(),
            _row('Trạng thái', data['isActive'] == 1 ? '🟢 Đang hoạt động' : '🔴 Offline'),
            _div(),
            _row('Entropy', '${data['entropy']}'),
            _div(),
            _row('Độ dài domain', '${data['domainLength']} ký tự'),
          ]),
          const SizedBox(height: 16),

          _section('Xác suất kiểm tra lại', [
            _probBar('An toàn', (data['probabilities_recheck'] as List)[0] as double, UiTheme.success),
            _probBar('Vi phạm', (data['probabilities_recheck'] as List)[1] as double, UiTheme.danger),
          ]),
          const SizedBox(height: 16),

          if ((data['flagSegment'] as String).isNotEmpty) ...[
            Text('Đoạn nội dung vi phạm',
              style: AppTypography.labelLarge.copyWith(color: UiTheme.textPrimary)),
            const SizedBox(height: 8),
            Container(
              width: double.infinity, padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: UiTheme.danger.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: UiTheme.danger.withValues(alpha: 0.15)),
              ),
              child: Text('"${data['flagSegment']}"',
                style: AppTypography.bodyMedium.copyWith(
                  color: UiTheme.danger, fontStyle: FontStyle.italic)),
            ),
            const SizedBox(height: 16),
          ],

          Text('Từ khóa phát hiện',
            style: AppTypography.labelLarge.copyWith(color: UiTheme.textPrimary)),
          const SizedBox(height: 8),
          ...(data['matchedKeywords'] as List).map((kw) => _kwRow(kw as Map)),
          const SizedBox(height: 16),

          _section('Ghi chú', [_row('Kết quả', '${data['note']}')]),
          const SizedBox(height: 24),

          Row(children: [
            Expanded(child: OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.flag_outlined, size: 18),
              label: const Text('Báo cáo sai'),
              style: OutlinedButton.styleFrom(
                foregroundColor: UiTheme.warning, side: BorderSide(color: UiTheme.warning),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            )),
            const SizedBox(width: 12),
            Expanded(child: ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.add_circle_outline, size: 18),
              label: const Text('Thêm whitelist'),
              style: UiTheme.primaryBtn.copyWith(
                minimumSize: WidgetStateProperty.all(const Size(0, 48)),
              ),
            )),
          ]),
        ]),
      ),
    );
  }

  Widget _section(String title, List<Widget> children) => Column(
    crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: AppTypography.labelLarge.copyWith(color: UiTheme.textPrimary)),
      const SizedBox(height: 8),
      Container(decoration: UiTheme.cardDecoration, child: Column(children: children)),
    ]);

  Widget _row(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: AppTypography.bodyMedium.copyWith(color: UiTheme.textSecondary)),
      Flexible(child: Text(value, style: AppTypography.bodyMedium.copyWith(color: UiTheme.textPrimary),
        textAlign: TextAlign.right)),
    ]),
  );

  Widget _div() => Divider(height: 1, color: UiTheme.border, indent: 16, endIndent: 16);

  Widget _probBar(String label, double value, Color color) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: AppTypography.bodyMedium.copyWith(color: UiTheme.textSecondary)),
        Text('${(value * 100).toStringAsFixed(1)}%',
          style: AppTypography.labelMedium.copyWith(color: color)),
      ]),
      const SizedBox(height: 6),
      ClipRRect(borderRadius: BorderRadius.circular(4),
        child: LinearProgressIndicator(value: value, minHeight: 6,
          backgroundColor: UiTheme.border, valueColor: AlwaysStoppedAnimation(color))),
    ]),
  );

  Widget _kwRow(Map kw) {
    final level = kw['violation_level'] as int;
    final color = level == 0 ? UiTheme.textSecondary : (level == 1 ? UiTheme.warning : UiTheme.danger);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: UiTheme.bgCard, borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 10),
        Expanded(child: Text('${kw['keyword']}',
          style: AppTypography.bodyMedium.copyWith(color: UiTheme.textPrimary))),
        Text('${kw['category']}',
          style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary)),
      ]),
    );
  }
}
