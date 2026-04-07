import 'package:flutter/material.dart';
import '../../../../app/theme/color_schemes.dart';
import '../../../../app/theme/typography.dart';
import '../../../ui_hub/ui_theme.dart';
import '../../../dashboard/mock/dashboard_mock.dart';

class QuotaScreen extends StatelessWidget {
  const QuotaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final quota = DashboardMock.quota;
    final normal = quota['normal'] as Map;
    final agent = quota['agent'] as Map;
    final resetSecs = quota['resets_in_seconds'] as int;
    final hours = resetSecs ~/ 3600;
    final mins = (resetSecs % 3600) ~/ 60;

    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: UiTheme.appBar(context, 'Hạn mức sử dụng'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Reset timer
          Container(
            padding: const EdgeInsets.all(14),
            decoration: UiTheme.cardDecoration,
            child: Row(children: [
              const Icon(Icons.timer_outlined, color: UiTheme.primary, size: 20),
              const SizedBox(width: 10),
              Text('Reset sau: ${hours}h ${mins}m',
                style: AppTypography.bodyMedium.copyWith(color: UiTheme.textPrimary)),
              const Spacer(),
              Container(width: 8, height: 8,
                decoration: BoxDecoration(color: UiTheme.success, shape: BoxShape.circle)),
              const SizedBox(width: 6),
              Text('Đang hoạt động',
                style: AppTypography.bodySmall.copyWith(color: UiTheme.success)),
            ]),
          ),
          const SizedBox(height: 20),

          Text('Đánh giá thường', style: AppTypography.h4.copyWith(color: UiTheme.textPrimary)),
          const SizedBox(height: 12),
          _quotaCard(
            used: normal['used'] as int, limit: normal['limit'] as int,
            remaining: normal['remaining'] as int, color: UiTheme.primary,
            icon: Icons.search_rounded, description: 'Quét domain đơn lẻ và batch file',
          ),
          const SizedBox(height: 20),

          Text('AI Agent', style: AppTypography.h4.copyWith(color: UiTheme.textPrimary)),
          const SizedBox(height: 12),
          _quotaCard(
            used: agent['used'] as int, limit: agent['limit'] as int,
            remaining: agent['remaining'] as int, color: AppColors.secondary,
            icon: Icons.psychology_rounded, description: 'Phân tích sâu nội dung website bằng AI',
          ),
          const SizedBox(height: 20),

          if ((agent['remaining'] as int) <= 1)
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
                  'Hạn mức AI Agent sắp hết. Nâng cấp tài khoản để sử dụng không giới hạn.',
                  style: AppTypography.bodySmall.copyWith(color: UiTheme.warning),
                )),
              ]),
            ),
          const SizedBox(height: 16),

          // Upgrade CTA
          Container(
            width: double.infinity, padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppGradients.gradientPrimaryLinear,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(children: [
              const Icon(Icons.rocket_launch_rounded, color: Colors.white, size: 32),
              const SizedBox(height: 12),
              Text('Nâng cấp tài khoản', style: AppTypography.h4.copyWith(color: Colors.white)),
              const SizedBox(height: 6),
              Text('Không giới hạn lượt quét, ưu tiên xử lý',
                style: AppTypography.bodySmall.copyWith(color: Colors.white70)),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white, foregroundColor: UiTheme.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text('Liên hệ nâng cấp', style: AppTypography.labelLarge.copyWith(color: UiTheme.primary)),
                ),
              ),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _quotaCard({
    required int used, required int limit, required int remaining,
    required Color color, required IconData icon, required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: UiTheme.cardDecoration,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('$remaining còn lại', style: AppTypography.h3.copyWith(color: color)),
            Text(description, style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary)),
          ]),
        ]),
        const SizedBox(height: 16),
        ClipRRect(borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(value: used / limit, minHeight: 8,
            backgroundColor: UiTheme.border, valueColor: AlwaysStoppedAnimation(color))),
        const SizedBox(height: 8),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Đã dùng: $used', style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary)),
          Text('Giới hạn: $limit', style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary)),
        ]),
      ]),
    );
  }
}
