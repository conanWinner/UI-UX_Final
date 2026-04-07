import 'package:flutter/material.dart';
import '../../../../app/theme/color_schemes.dart';
import '../../../../app/theme/typography.dart';
import '../../../ui_hub/ui_theme.dart';

/// Result=22: Có khả năng giả mạo
class ScanResultFakeScreen extends StatelessWidget {
  const ScanResultFakeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: UiTheme.appBar(context, 'Kết quả quét',
        actions: [IconButton(icon: Icon(Icons.share_outlined, color: UiTheme.textSecondary), onPressed: () {})]),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          Container(
            width: double.infinity, padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: AppColors.attention.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.attention.withValues(alpha: 0.3)),
            ),
            child: Column(children: [
              Container(
                width: 72, height: 72,
                decoration: BoxDecoration(color: AppColors.attention.withValues(alpha: 0.15), shape: BoxShape.circle),
                child: Icon(Icons.content_copy_rounded, color: AppColors.attention, size: 40),
              ),
              const SizedBox(height: 16),
              Text('GIẢ MẠO', style: AppTypography.h2.copyWith(color: AppColors.attention, letterSpacing: 2)),
              const SizedBox(height: 6),
              Text('vietcombank-fake.net', style: AppTypography.h3.copyWith(color: UiTheme.textPrimary)),
              const SizedBox(height: 8),
              UiTheme.badge('🎭 Có khả năng giả mạo', AppColors.attention),
            ]),
          ),
          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.danger10,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.danger30),
            ),
            child: Row(children: [
              Icon(Icons.warning_amber_rounded, color: UiTheme.danger, size: 18),
              const SizedBox(width: 10),
              Expanded(child: Text(
                'Trang web này có thể đang giả mạo thương hiệu hoặc tổ chức uy tín. Tuyệt đối không nhập thông tin cá nhân!',
                style: AppTypography.bodySmall.copyWith(color: UiTheme.danger, height: 1.5),
              )),
            ]),
          ),
          const SizedBox(height: 16),

          _infoCard([
            _row('Phân loại', 'Giả mạo thương hiệu'),
            _div(),
            _row('Domain gốc bị giả mạo', 'vietcombank.com.vn'),
            _div(),
            _row('Mã kết quả', 'result=22'),
            _div(),
            _row('Cập nhật', '07/04/2026'),
          ]),
          const SizedBox(height: 16),

          _infoCard([
            _probBar('An toàn', 0.15, UiTheme.success),
            _probBar('Giả mạo', 0.85, AppColors.attention),
          ]),
          const SizedBox(height: 24),

          Row(children: [
            Expanded(child: OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.flag_outlined, size: 18),
              label: const Text('Báo cáo sai'),
              style: OutlinedButton.styleFrom(
                foregroundColor: UiTheme.warning, side: BorderSide(color: UiTheme.warning),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            )),
            const SizedBox(width: 12),
            Expanded(child: ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.search_rounded, size: 18),
              label: const Text('Quét tiếp'),
              style: UiTheme.primaryBtn.copyWith(minimumSize: WidgetStateProperty.all(const Size(0, 52))),
            )),
          ]),
        ]),
      ),
    );
  }

  Widget _infoCard(List<Widget> c) => Container(decoration: UiTheme.cardDecoration, child: Column(children: c));
  Widget _row(String l, String v) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(l, style: AppTypography.bodyMedium.copyWith(color: UiTheme.textSecondary)),
      Flexible(child: Text(v, style: AppTypography.bodyMedium.copyWith(color: UiTheme.textPrimary), textAlign: TextAlign.right)),
    ]));
  Widget _div() => Divider(height: 1, color: UiTheme.border, indent: 16, endIndent: 16);
  Widget _probBar(String l, double v, Color c) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(l, style: AppTypography.bodyMedium.copyWith(color: UiTheme.textSecondary)),
        Text('${(v * 100).toStringAsFixed(1)}%', style: AppTypography.labelMedium.copyWith(color: c)),
      ]),
      const SizedBox(height: 6),
      ClipRRect(borderRadius: BorderRadius.circular(4),
        child: LinearProgressIndicator(value: v, minHeight: 6, backgroundColor: UiTheme.border,
          valueColor: AlwaysStoppedAnimation(c))),
    ]));
}
