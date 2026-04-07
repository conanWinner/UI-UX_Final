import 'package:flutter/material.dart';
import '../../../../app/theme/typography.dart';
import '../../../ui_hub/ui_theme.dart';

class ScanResultViolationScreen extends StatelessWidget {
  const ScanResultViolationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: UiTheme.appBar(context, 'Kết quả quét',
        actions: [IconButton(icon: Icon(Icons.share_outlined, color: UiTheme.textSecondary), onPressed: () {})]),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          // Violation banner
          Container(
            width: double.infinity, padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: UiTheme.danger.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: UiTheme.danger.withValues(alpha: 0.25)),
            ),
            child: Column(children: [
              Container(
                width: 72, height: 72,
                decoration: BoxDecoration(
                  color: UiTheme.danger.withValues(alpha: 0.12), shape: BoxShape.circle,
                ),
                child: Icon(Icons.dangerous_rounded, color: UiTheme.danger, size: 40),
              ),
              const SizedBox(height: 16),
              Text('VI PHẠM', style: AppTypography.h2.copyWith(
                color: UiTheme.danger, letterSpacing: 2,
              )),
              const SizedBox(height: 6),
              Text('fabet.com', style: AppTypography.h3.copyWith(color: UiTheme.textPrimary)),
              const SizedBox(height: 8),
              UiTheme.badge('🎰 Cờ bạc', UiTheme.danger),
            ]),
          ),
          const SizedBox(height: 16),

          // Warning
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: UiTheme.warning.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: UiTheme.warning.withValues(alpha: 0.3)),
            ),
            child: Row(children: [
              Icon(Icons.warning_amber_rounded, color: UiTheme.warning, size: 20),
              const SizedBox(width: 10),
              Expanded(child: Text(
                'Trang web này có dấu hiệu vi phạm pháp luật. Không nên truy cập!',
                style: AppTypography.bodySmall.copyWith(color: UiTheme.warning),
              )),
            ]),
          ),
          const SizedBox(height: 16),

          _infoCard([
            _row('Phân loại', '🎰 Cờ bạc'),
            _divider(),
            _row('Mô hình', 'v2_multitask_segment_hf'),
            _divider(),
            _row('Trạng thái', '🟢 Đang hoạt động'),
            _divider(),
            _row('Cập nhật', '07/04/2026'),
          ]),
          const SizedBox(height: 16),

          _infoCard([
            _probBar('An toàn', 0.38, UiTheme.success),
            _probBar('Vi phạm', 0.62, UiTheme.danger),
          ]),
          const SizedBox(height: 16),

          // Flag segment
          Container(
            width: double.infinity, padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: UiTheme.danger.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: UiTheme.danger.withValues(alpha: 0.15)),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Đoạn nội dung vi phạm',
                style: AppTypography.labelMedium.copyWith(color: UiTheme.textPrimary)),
              const SizedBox(height: 8),
              Text('"Fabet - Trang Cá Độ Cá Cược Bóng Đá Online"',
                style: AppTypography.bodyMedium.copyWith(
                  color: UiTheme.danger, fontStyle: FontStyle.italic)),
            ]),
          ),
          const SizedBox(height: 16),

          // Keywords
          Container(
            padding: const EdgeInsets.all(14),
            decoration: UiTheme.cardDecoration,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Từ khóa vi phạm',
                style: AppTypography.labelLarge.copyWith(color: UiTheme.textPrimary)),
              const SizedBox(height: 10),
              _kwChip('cá cược', 'Cờ bạc', UiTheme.danger),
            ]),
          ),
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

  Widget _kwChip(String kw, String cat, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(8),
      border: Border.all(color: color.withValues(alpha: 0.2)),
    ),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 6, height: 6, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
      const SizedBox(width: 8),
      Text(kw, style: AppTypography.bodySmall.copyWith(color: color, fontWeight: FontWeight.w600)),
      const SizedBox(width: 6),
      Text('• $cat', style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary)),
    ]),
  );
}
