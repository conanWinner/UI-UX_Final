import 'package:flutter/material.dart';
import '../../../../app/theme/typography.dart';
import '../../../ui_hub/ui_theme.dart';
import 'login_screen.dart';

class VerifyEmailScreen extends StatelessWidget {
  final String email;
  const VerifyEmailScreen({super.key, required this.email});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(
              width: 88, height: 88,
              decoration: BoxDecoration(color: UiTheme.primaryLight, shape: BoxShape.circle),
              child: const Icon(Icons.mark_email_unread_outlined, color: UiTheme.primary, size: 44),
            ),
            const SizedBox(height: 28),
            Text('Xác thực email', style: AppTypography.h1.copyWith(color: UiTheme.textPrimary)),
            const SizedBox(height: 12),
            Text(
              'Chúng tôi đã gửi email xác thực đến\n$email',
              textAlign: TextAlign.center,
              style: AppTypography.bodyMedium.copyWith(color: UiTheme.textSecondary, height: 1.5),
            ),
            const SizedBox(height: 28),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: UiTheme.sectionDecoration,
              child: Column(children: [
                _step(1, 'Mở email của bạn', true),
                const SizedBox(height: 12),
                _step(2, 'Tìm email từ ShieldNet', false),
                const SizedBox(height: 12),
                _step(3, 'Nhấn vào link xác thực', false),
                const SizedBox(height: 12),
                _step(4, 'Quay lại đăng nhập', false),
              ]),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity, height: 52,
              child: ElevatedButton(
                onPressed: () => Navigator.pushAndRemoveUntil(context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()), (r) => false),
                style: UiTheme.primaryBtn,
                child: const Text('Về trang đăng nhập'),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () {},
              child: Text('Gửi lại email xác thực',
                style: AppTypography.labelMedium.copyWith(color: UiTheme.primary)),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _step(int num, String text, bool active) {
    return Row(children: [
      Container(
        width: 28, height: 28,
        decoration: BoxDecoration(
          color: active ? UiTheme.primary : UiTheme.border,
          shape: BoxShape.circle,
        ),
        child: Center(child: Text('$num', style: AppTypography.labelSmall.copyWith(
          color: active ? Colors.white : UiTheme.textSecondary, fontWeight: FontWeight.bold,
        ))),
      ),
      const SizedBox(width: 12),
      Text(text, style: AppTypography.bodyMedium.copyWith(
        color: active ? UiTheme.textPrimary : UiTheme.textSecondary,
      )),
    ]);
  }
}
