import 'package:flutter/material.dart';
import '../../../../app/theme/typography.dart';
import '../../../ui_hub/ui_theme.dart';
import 'manage_subscription_screen.dart';

class PaymentSuccessScreen extends StatelessWidget {
  const PaymentSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            // Success animation placeholder
            Container(
              width: 120, height: 120,
              decoration: BoxDecoration(
                color: UiTheme.success.withValues(alpha: 0.1), shape: BoxShape.circle,
              ),
              child: Icon(Icons.check_circle_rounded, color: UiTheme.success, size: 64),
            ),
            const SizedBox(height: 28),
            Text('Thanh toán thành công!', style: AppTypography.h1.copyWith(color: UiTheme.textPrimary),
              textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Text('Chào mừng bạn đến với ShieldNet Pro!\nTất cả tính năng đã được kích hoạt.',
              style: AppTypography.bodyMedium.copyWith(color: UiTheme.textSecondary, height: 1.5),
              textAlign: TextAlign.center),
            const SizedBox(height: 32),

            // What's unlocked
            Container(
              padding: const EdgeInsets.all(16),
              decoration: UiTheme.cardDecoration,
              child: Column(children: [
                _unlocked('100 lượt quét/ngày'),
                _unlocked('5 lượt AI Agent/ngày'),
                _unlocked('Lịch sử không giới hạn'),
                _unlocked('Export kết quả CSV/Excel'),
              ]),
            ),
            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity, height: 52,
              child: ElevatedButton(
                onPressed: () => Navigator.pushAndRemoveUntil(context,
                  MaterialPageRoute(builder: (_) => const ManageSubscriptionScreen()),
                  (r) => r.isFirst),
                style: UiTheme.primaryBtn,
                child: const Text('Bắt đầu sử dụng Pro'),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.pushNamedAndRemoveUntil(context, '/home', (r) => false),
              child: Text('Về trang chủ', style: AppTypography.labelMedium.copyWith(color: UiTheme.textSecondary)),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _unlocked(String label) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(children: [
      Icon(Icons.check_circle_rounded, color: UiTheme.success, size: 18),
      const SizedBox(width: 10),
      Text(label, style: AppTypography.bodyMedium.copyWith(color: UiTheme.textPrimary)),
    ]),
  );
}
