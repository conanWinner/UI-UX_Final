import 'package:flutter/material.dart';
import '../../../../app/theme/color_schemes.dart';
import '../../../../app/theme/typography.dart';
import '../../../ui_hub/ui_theme.dart';

// ── Profile Stats Detail ──────────────────────────────────────────────────────
class ProfileStatsScreen extends StatelessWidget {
  const ProfileStatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: UiTheme.appBar(context, 'Thống kê của tôi'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Summary cards
          Row(children: [
            Expanded(child: _bigStat('248', 'Tổng quét', UiTheme.primary, Icons.search_rounded)),
            const SizedBox(width: 12),
            Expanded(child: _bigStat('67', 'Vi phạm', UiTheme.danger, Icons.warning_amber_rounded)),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _bigStat('12', 'AI Agent', AppColors.secondary, Icons.psychology_rounded)),
            const SizedBox(width: 12),
            Expanded(child: _bigStat('3', 'Batch', UiTheme.info, Icons.batch_prediction_rounded)),
          ]),
          const SizedBox(height: 24),

          Text('Hoạt động 7 ngày qua', style: AppTypography.h4.copyWith(color: UiTheme.textPrimary)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: UiTheme.cardDecoration,
            child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: ['T2','T3','T4','T5','T6','T7','CN'].map((d) =>
                  Text(d, style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary))).toList()),
              const SizedBox(height: 12),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [12, 8, 25, 15, 30, 20, 18].map((v) => Container(
                  width: 28, height: v.toDouble() * 2,
                  decoration: BoxDecoration(
                    color: UiTheme.primary.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(4),
                  ),
                )).toList()),
            ]),
          ),
          const SizedBox(height: 24),

          Text('Phân loại vi phạm', style: AppTypography.h4.copyWith(color: UiTheme.textPrimary)),
          const SizedBox(height: 12),
          Container(
            decoration: UiTheme.cardDecoration,
            child: Column(children: [
              _typeRow('Cờ bạc', 28, 67, UiTheme.danger),
              _div(),
              _typeRow('Phishing', 19, 67, AppColors.attention),
              _div(),
              _typeRow('Nội dung 18+', 12, 67, AppColors.secondary),
              _div(),
              _typeRow('Vay tín dụng', 8, 67, UiTheme.warning),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _bigStat(String value, String label, Color color, IconData icon) => Container(
    padding: const EdgeInsets.all(16),
    decoration: UiTheme.cardDecoration,
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
        child: Icon(icon, color: color, size: 18),
      ),
      const SizedBox(height: 10),
      Text(value, style: AppTypography.h2.copyWith(color: UiTheme.textPrimary)),
      Text(label, style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary)),
    ]),
  );

  Widget _typeRow(String label, int count, int total, Color color) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    child: Row(children: [
      Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
      const SizedBox(width: 10),
      Expanded(child: Text(label, style: AppTypography.bodyMedium.copyWith(color: UiTheme.textPrimary))),
      Text('$count', style: AppTypography.labelMedium.copyWith(color: color)),
      const SizedBox(width: 12),
      SizedBox(
        width: 80,
        child: ClipRRect(borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(value: count / total, minHeight: 6,
            backgroundColor: UiTheme.border, valueColor: AlwaysStoppedAnimation(color))),
      ),
    ]),
  );

  Widget _div() => Divider(height: 1, color: UiTheme.border, indent: 16, endIndent: 16);
}

// ── Delete Account ────────────────────────────────────────────────────────────
class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key});
  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  final _confirmCtrl = TextEditingController();
  bool _confirmed = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: UiTheme.appBar(context, 'Xóa tài khoản'),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: UiTheme.danger.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: UiTheme.danger.withValues(alpha: 0.2)),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(Icons.warning_amber_rounded, color: UiTheme.danger, size: 20),
                const SizedBox(width: 8),
                Text('Hành động không thể hoàn tác', style: AppTypography.labelMedium.copyWith(color: UiTheme.danger)),
              ]),
              const SizedBox(height: 10),
              ...[
                'Tất cả dữ liệu sẽ bị xóa vĩnh viễn',
                'Lịch sử quét sẽ không thể khôi phục',
                'Gói Pro sẽ bị hủy ngay lập tức',
              ].map((l) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(children: [
                  Icon(Icons.remove_circle_outline, color: UiTheme.danger, size: 14),
                  const SizedBox(width: 8),
                  Text(l, style: AppTypography.bodySmall.copyWith(color: UiTheme.danger)),
                ]),
              )),
            ]),
          ),
          const SizedBox(height: 24),

          Text('Nhập "XÓA TÀI KHOẢN" để xác nhận',
            style: AppTypography.labelMedium.copyWith(color: UiTheme.textSecondary)),
          const SizedBox(height: 8),
          TextField(
            controller: _confirmCtrl,
            onChanged: (v) => setState(() => _confirmed = v == 'XÓA TÀI KHOẢN'),
            style: AppTypography.bodyMedium.copyWith(color: UiTheme.textPrimary),
            decoration: UiTheme.inputDecoration('XÓA TÀI KHOẢN'),
          ),
          const Spacer(),

          SizedBox(
            width: double.infinity, height: 52,
            child: ElevatedButton(
              onPressed: _confirmed ? () => Navigator.pushNamedAndRemoveUntil(context, '/login', (r) => false) : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: UiTheme.danger, foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                minimumSize: const Size(double.infinity, 52),
              ),
              child: const Text('Xóa tài khoản vĩnh viễn'),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity, height: 52,
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              style: UiTheme.outlinedBtn,
              child: const Text('Hủy'),
            ),
          ),
        ]),
      ),
    );
  }
}
