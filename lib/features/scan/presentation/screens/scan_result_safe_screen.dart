import 'package:flutter/material.dart';
import '../../../../app/theme/typography.dart';
import '../../../ui_hub/ui_theme.dart';

class ScanResultSafeScreen extends StatelessWidget {
  const ScanResultSafeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: UiTheme.appBar(context, 'Kết quả quét',
        actions: [IconButton(icon: Icon(Icons.share_outlined, color: UiTheme.textSecondary), onPressed: () {})]),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          // Safe banner
          Container(
            width: double.infinity, padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: UiTheme.success.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: UiTheme.success.withValues(alpha: 0.25)),
            ),
            child: Column(children: [
              Container(
                width: 72, height: 72,
                decoration: BoxDecoration(
                  color: UiTheme.success.withValues(alpha: 0.15), shape: BoxShape.circle,
                ),
                child: Icon(Icons.verified_user_rounded, color: UiTheme.success, size: 40),
              ),
              const SizedBox(height: 16),
              Text('AN TOÀN', style: AppTypography.h2.copyWith(
                color: UiTheme.success, letterSpacing: 2,
              )),
              const SizedBox(height: 6),
              Text('google.com', style: AppTypography.h3.copyWith(color: UiTheme.textPrimary)),
              const SizedBox(height: 4),
              Text('Không phát hiện mối đe dọa',
                style: AppTypography.bodyMedium.copyWith(color: UiTheme.textSecondary)),
            ]),
          ),
          const SizedBox(height: 20),

          _infoCard([
            _row('Phân loại', 'Tìm kiếm'),
            _divider(),
            _row('Mô hình', 'v2_multitask_segment_hf'),
            _divider(),
            _row('Trạng thái', '🟢 Đang hoạt động'),
            _divider(),
            _row('Cập nhật', '07/04/2026'),
          ]),
          const SizedBox(height: 16),

          _infoCard([
            _probBar('An toàn', 0.95, UiTheme.success),
            _probBar('Vi phạm', 0.05, UiTheme.danger),
          ]),
          const SizedBox(height: 24),

          Row(children: [
            Expanded(child: OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.flag_outlined, size: 18),
              label: const Text('Báo cáo sai'),
              style: OutlinedButton.styleFrom(
                foregroundColor: UiTheme.warning,
                side: BorderSide(color: UiTheme.warning),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            )),
            const SizedBox(width: 12),
            Expanded(child: ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.search_rounded, size: 18),
              label: const Text('Quét tiếp'),
              style: UiTheme.primaryBtn.copyWith(
                minimumSize: WidgetStateProperty.all(const Size(0, 52)),
              ),
            )),
          ]),
        ]),
      ),
    );
  }

  Widget _infoCard(List<Widget> children) => Container(
    decoration: UiTheme.cardDecoration, child: Column(children: children));

  Widget _row(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: AppTypography.bodyMedium.copyWith(color: UiTheme.textSecondary)),
      Text(value, style: AppTypography.bodyMedium.copyWith(color: UiTheme.textPrimary)),
    ]),
  );

  Widget _divider() => Divider(height: 1, color: UiTheme.border, indent: 16, endIndent: 16);

  Widget _probBar(String label, double value, Color color) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
}
