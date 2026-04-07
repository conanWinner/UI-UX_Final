import 'package:flutter/material.dart';
import '../../../../app/theme/typography.dart';
import '../../../ui_hub/ui_theme.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailCtrl = TextEditingController();
  bool _loading = false;
  bool _sent = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: UiTheme.appBar(context, 'Quên mật khẩu'),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: _sent ? _buildSuccess() : _buildForm(),
      ),
    );
  }

  Widget _buildForm() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        width: 56, height: 56,
        decoration: BoxDecoration(color: UiTheme.primaryLight, borderRadius: BorderRadius.circular(14)),
        child: const Icon(Icons.lock_reset, color: UiTheme.primary, size: 28),
      ),
      const SizedBox(height: 20),
      Text('Đặt lại mật khẩu', style: AppTypography.h2.copyWith(color: UiTheme.textPrimary)),
      const SizedBox(height: 8),
      Text('Nhập email đăng ký để nhận link đặt lại mật khẩu.',
        style: AppTypography.bodyMedium.copyWith(color: UiTheme.textSecondary, height: 1.5)),
      const SizedBox(height: 28),
      Text('Email', style: AppTypography.labelMedium.copyWith(color: UiTheme.textSecondary)),
      const SizedBox(height: 8),
      TextField(
        controller: _emailCtrl,
        keyboardType: TextInputType.emailAddress,
        style: AppTypography.bodyMedium.copyWith(color: UiTheme.textPrimary),
        decoration: UiTheme.inputDecoration('example@email.com', prefix: Icons.email_outlined),
      ),
      const SizedBox(height: 28),
      SizedBox(
        width: double.infinity, height: 52,
        child: ElevatedButton(
          onPressed: _loading ? null : () async {
            setState(() => _loading = true);
            await Future.delayed(const Duration(seconds: 1));
            setState(() { _loading = false; _sent = true; });
          },
          style: UiTheme.primaryBtn,
          child: _loading
            ? const SizedBox(width: 20, height: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
            : const Text('Gửi link đặt lại'),
        ),
      ),
    ]);
  }

  Widget _buildSuccess() {
    return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const SizedBox(height: 40),
      Container(
        width: 88, height: 88,
        decoration: BoxDecoration(color: UiTheme.success.withValues(alpha: 0.1), shape: BoxShape.circle),
        child: Icon(Icons.check_circle_outline, color: UiTheme.success, size: 48),
      ),
      const SizedBox(height: 24),
      Text('Email đã được gửi!', style: AppTypography.h2.copyWith(color: UiTheme.textPrimary)),
      const SizedBox(height: 12),
      Text(
        'Kiểm tra hộp thư ${_emailCtrl.text}\nvà làm theo hướng dẫn.',
        textAlign: TextAlign.center,
        style: AppTypography.bodyMedium.copyWith(color: UiTheme.textSecondary, height: 1.5),
      ),
      const SizedBox(height: 40),
      SizedBox(
        width: double.infinity, height: 52,
        child: ElevatedButton(
          onPressed: () => Navigator.pop(context),
          style: UiTheme.primaryBtn,
          child: const Text('Về đăng nhập'),
        ),
      ),
      const SizedBox(height: 12),
      TextButton(
        onPressed: () => setState(() => _sent = false),
        child: Text('Gửi lại', style: AppTypography.labelMedium.copyWith(color: UiTheme.primary)),
      ),
    ]);
  }
}
