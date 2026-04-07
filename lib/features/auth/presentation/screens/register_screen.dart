import 'package:flutter/material.dart';
import '../../../../app/theme/color_schemes.dart';
import '../../../../app/theme/typography.dart';
import '../../../ui_hub/ui_theme.dart';
import 'verify_email_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _usernameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _obscure = true;
  bool _obscureConfirm = true;
  bool _loading = false;
  bool _agreed = false;
  String? _error;

  void _register() async {
    if (!_agreed) { setState(() => _error = 'Vui lòng đồng ý với điều khoản sử dụng.'); return; }
    if (_passwordCtrl.text != _confirmCtrl.text) { setState(() => _error = 'Mật khẩu xác nhận không khớp.'); return; }
    setState(() { _loading = true; _error = null; });
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) Navigator.pushReplacement(context,
      MaterialPageRoute(builder: (_) => VerifyEmailScreen(email: _emailCtrl.text)));
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: UiTheme.appBar(context, 'Đăng ký'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Tạo tài khoản mới', style: AppTypography.h2.copyWith(color: UiTheme.textPrimary)),
          const SizedBox(height: 4),
          Text('Điền thông tin để bắt đầu sử dụng ShieldNet',
            style: AppTypography.bodyMedium.copyWith(color: UiTheme.textSecondary)),
          const SizedBox(height: 24),

          Row(children: [
            Expanded(child: _field('Họ', _lastNameCtrl, Icons.person_outline)),
            const SizedBox(width: 12),
            Expanded(child: _field('Tên', _firstNameCtrl, Icons.person_outline)),
          ]),
          const SizedBox(height: 16),
          _field('Tên đăng nhập *', _usernameCtrl, Icons.alternate_email),
          const SizedBox(height: 16),
          _field('Email *', _emailCtrl, Icons.email_outlined),
          const SizedBox(height: 16),
          _passField('Mật khẩu *', _passwordCtrl, _obscure, () => setState(() => _obscure = !_obscure)),
          const SizedBox(height: 8),
          _passwordStrength(),
          const SizedBox(height: 16),
          _passField('Xác nhận mật khẩu *', _confirmCtrl, _obscureConfirm,
            () => setState(() => _obscureConfirm = !_obscureConfirm)),
          const SizedBox(height: 16),

          Row(children: [
            Checkbox(
              value: _agreed,
              onChanged: (v) => setState(() => _agreed = v ?? false),
              activeColor: UiTheme.primary,
              side: BorderSide(color: UiTheme.border),
            ),
            Expanded(child: RichText(text: TextSpan(
              style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary),
              children: [
                const TextSpan(text: 'Tôi đồng ý với '),
                TextSpan(text: 'Điều khoản sử dụng',
                  style: AppTypography.bodySmall.copyWith(color: UiTheme.primary, fontWeight: FontWeight.w600)),
                const TextSpan(text: ' và '),
                TextSpan(text: 'Chính sách bảo mật',
                  style: AppTypography.bodySmall.copyWith(color: UiTheme.primary, fontWeight: FontWeight.w600)),
              ],
            ))),
          ]),

          if (_error != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.danger10, borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.danger30),
              ),
              child: Row(children: [
                const Icon(Icons.error_outline, color: AppColors.danger, size: 16),
                const SizedBox(width: 8),
                Expanded(child: Text(_error!, style: AppTypography.bodySmall.copyWith(color: AppColors.danger))),
              ]),
            ),
          ],
          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity, height: 52,
            child: ElevatedButton(
              onPressed: _loading ? null : _register,
              style: UiTheme.primaryBtn,
              child: _loading
                ? const SizedBox(width: 20, height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Text('Tạo tài khoản'),
            ),
          ),
          const SizedBox(height: 24),
        ]),
      ),
    );
  }

  Widget _passwordStrength() {
    final pass = _passwordCtrl.text;
    int s = 0;
    if (pass.length >= 8) s++;
    if (pass.contains(RegExp(r'[A-Z]'))) s++;
    if (pass.contains(RegExp(r'[0-9]'))) s++;
    if (pass.contains(RegExp(r'[!@#\$%^&*]'))) s++;
    final labels = ['', 'Yếu', 'Trung bình', 'Mạnh', 'Rất mạnh'];
    final colors = [Colors.grey, AppColors.danger, AppColors.warning, AppColors.success60, AppColors.success];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: List.generate(4, (i) => Expanded(
        child: Container(height: 4, margin: EdgeInsets.only(right: i < 3 ? 4 : 0),
          decoration: BoxDecoration(
            color: i < s ? colors[s] : UiTheme.border,
            borderRadius: BorderRadius.circular(2),
          )),
      ))),
      if (pass.isNotEmpty) ...[
        const SizedBox(height: 4),
        Text('Độ mạnh: ${labels[s]}',
          style: AppTypography.bodySmall.copyWith(color: colors[s])),
      ],
    ]);
  }

  Widget _field(String label, TextEditingController ctrl, IconData icon) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: AppTypography.labelMedium.copyWith(color: UiTheme.textSecondary)),
      const SizedBox(height: 8),
      TextField(
        controller: ctrl,
        style: AppTypography.bodyMedium.copyWith(color: UiTheme.textPrimary),
        onChanged: (_) => setState(() {}),
        decoration: UiTheme.inputDecoration('Nhập $label', prefix: icon),
      ),
    ]);
  }

  Widget _passField(String label, TextEditingController ctrl, bool obscure, VoidCallback toggle) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: AppTypography.labelMedium.copyWith(color: UiTheme.textSecondary)),
      const SizedBox(height: 8),
      TextField(
        controller: ctrl, obscureText: obscure,
        style: AppTypography.bodyMedium.copyWith(color: UiTheme.textPrimary),
        onChanged: (_) => setState(() {}),
        decoration: UiTheme.inputDecoration('Nhập $label', prefix: Icons.lock_outline).copyWith(
          suffixIcon: IconButton(
            icon: Icon(obscure ? Icons.visibility_off : Icons.visibility,
              color: UiTheme.textSecondary, size: 20),
            onPressed: toggle,
          ),
        ),
      ),
    ]);
  }
}
