import 'package:flutter/material.dart';
import '../../../../app/theme/typography.dart';
import '../../../ui_hub/ui_theme.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});
  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _currentCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _loading = false;
  bool _success = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: UiTheme.appBar(context, 'Đổi mật khẩu'),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: _success ? _buildSuccess() : _buildForm(),
      ),
    );
  }

  Widget _buildForm() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _passField('Mật khẩu hiện tại', _currentCtrl),
      const SizedBox(height: 16),
      _passField('Mật khẩu mới', _newCtrl),
      const SizedBox(height: 16),
      _passField('Xác nhận mật khẩu mới', _confirmCtrl),
      const Spacer(),
      SizedBox(
        width: double.infinity, height: 52,
        child: ElevatedButton(
          onPressed: _loading ? null : () async {
            setState(() => _loading = true);
            await Future.delayed(const Duration(seconds: 1));
            setState(() { _loading = false; _success = true; });
          },
          style: UiTheme.primaryBtn,
          child: _loading
            ? const SizedBox(width: 20, height: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
            : const Text('Cập nhật mật khẩu'),
        ),
      ),
    ]);
  }

  Widget _buildSuccess() {
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(
        width: 80, height: 80,
        decoration: BoxDecoration(color: UiTheme.success.withValues(alpha: 0.1), shape: BoxShape.circle),
        child: Icon(Icons.check_circle_rounded, color: UiTheme.success, size: 44),
      ),
      const SizedBox(height: 20),
      Text('Đổi mật khẩu thành công!', style: AppTypography.h2.copyWith(color: UiTheme.textPrimary)),
      const SizedBox(height: 8),
      Text('Mật khẩu của bạn đã được cập nhật.',
        style: AppTypography.bodyMedium.copyWith(color: UiTheme.textSecondary)),
      const SizedBox(height: 32),
      SizedBox(
        width: double.infinity, height: 52,
        child: ElevatedButton(
          onPressed: () => Navigator.pop(context),
          style: UiTheme.primaryBtn,
          child: const Text('Xong'),
        ),
      ),
    ]));
  }

  Widget _passField(String label, TextEditingController ctrl) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: AppTypography.labelMedium.copyWith(color: UiTheme.textSecondary)),
      const SizedBox(height: 8),
      TextField(
        controller: ctrl, obscureText: true,
        style: AppTypography.bodyMedium.copyWith(color: UiTheme.textPrimary),
        decoration: UiTheme.inputDecoration('Nhập $label', prefix: Icons.lock_outline),
      ),
    ]);
  }
}
