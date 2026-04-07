import 'package:flutter/material.dart';
import '../../../../app/theme/color_schemes.dart';
import '../../../../app/theme/typography.dart';
import '../../../ui_hub/ui_theme.dart';
import 'cancel_subscription_screen.dart';

class ManageSubscriptionScreen extends StatelessWidget {
  const ManageSubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: UiTheme.appBar(context, 'Quản lý gói'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Current plan
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppGradients.gradientPrimaryLinear,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.workspace_premium_rounded, color: Colors.white, size: 24),
                const SizedBox(width: 8),
                Text('ShieldNet Pro', style: AppTypography.h3.copyWith(color: Colors.white)),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text('Đang hoạt động', style: AppTypography.labelSmall.copyWith(color: Colors.white)),
                ),
              ]),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(child: _planStat('Gói', 'Hàng tháng')),
                Expanded(child: _planStat('Giá', '49.000đ/tháng')),
                Expanded(child: _planStat('Gia hạn', '07/05/2026')),
              ]),
            ]),
          ),
          const SizedBox(height: 20),

          // Usage this month
          Text('Sử dụng tháng này', style: AppTypography.h4.copyWith(color: UiTheme.textPrimary)),
          const SizedBox(height: 12),
          _usageCard('Lượt quét', 67, 100, UiTheme.primary),
          const SizedBox(height: 8),
          _usageCard('AI Agent', 3, 5, AppColors.secondary),
          const SizedBox(height: 20),

          // Actions
          Text('Quản lý', style: AppTypography.h4.copyWith(color: UiTheme.textPrimary)),
          const SizedBox(height: 12),
          Container(
            decoration: UiTheme.cardDecoration,
            child: Column(children: [
              _actionItem(Icons.swap_horiz_rounded, 'Chuyển sang gói năm', 'Tiết kiệm 33%', UiTheme.primary, () {}),
              Divider(height: 1, color: UiTheme.border),
              _actionItem(Icons.receipt_long_rounded, 'Lịch sử thanh toán', '', UiTheme.textSecondary, () {}),
              Divider(height: 1, color: UiTheme.border),
              _actionItem(Icons.cancel_outlined, 'Hủy gói', 'Có hiệu lực cuối kỳ', UiTheme.danger,
                () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CancelSubscriptionScreen()))),
            ]),
          ),
          const SizedBox(height: 20),

          // Benefits reminder
          Container(
            padding: const EdgeInsets.all(16),
            decoration: UiTheme.sectionDecoration,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Quyền lợi Pro của bạn', style: AppTypography.labelLarge.copyWith(color: UiTheme.textPrimary)),
              const SizedBox(height: 12),
              ...[
                '100 lượt quét/ngày',
                '5 lượt AI Agent/ngày',
                'Lịch sử không giới hạn',
                'Export CSV/Excel',
              ].map((b) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(children: [
                  Icon(Icons.check_circle_rounded, color: UiTheme.success, size: 16),
                  const SizedBox(width: 8),
                  Text(b, style: AppTypography.bodyMedium.copyWith(color: UiTheme.textPrimary)),
                ]),
              )),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _planStat(String label, String value) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(label, style: AppTypography.bodySmall.copyWith(color: Colors.white70)),
    const SizedBox(height: 2),
    Text(value, style: AppTypography.labelMedium.copyWith(color: Colors.white)),
  ]);

  Widget _usageCard(String label, int used, int limit, Color color) => Container(
    padding: const EdgeInsets.all(14),
    decoration: UiTheme.cardDecoration,
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: AppTypography.labelMedium.copyWith(color: UiTheme.textPrimary)),
        Text('$used/$limit', style: AppTypography.labelMedium.copyWith(color: color)),
      ]),
      const SizedBox(height: 8),
      ClipRRect(borderRadius: BorderRadius.circular(4),
        child: LinearProgressIndicator(value: used / limit, minHeight: 6,
          backgroundColor: UiTheme.border, valueColor: AlwaysStoppedAnimation(color))),
    ]),
  );

  Widget _actionItem(IconData icon, String label, String sub, Color color, VoidCallback onTap) =>
    InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: AppTypography.bodyMedium.copyWith(color: color)),
            if (sub.isNotEmpty)
              Text(sub, style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary)),
          ])),
          Icon(Icons.arrow_forward_ios, color: UiTheme.textHint, size: 14),
        ]),
      ),
    );
}
