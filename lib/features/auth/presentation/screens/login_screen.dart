import 'package:flutter/material.dart';
import '../../../../app/theme/color_schemes.dart';
import '../../../../app/theme/typography.dart';
import '../../../ui_hub/ui_theme.dart';
import 'register_screen.dart';
import 'forgot_password_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String? _error;

  void _login() async {
    setState(() { _loading = true; _error = null; });
    await Future.delayed(const Duration(seconds: 1));
    if (_usernameCtrl.text == 'demo' && _passwordCtrl.text == '123456') {
      if (mounted) Navigator.pushReplacementNamed(context, '/home');
    } else {
      setState(() => _error = 'Tên đăng nhập hoặc mật khẩu không đúng.');
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              // Logo
              Center(
                child: Container(
                  width: 72, height: 72,
                  decoration: BoxDecoration(
                    color: UiTheme.primaryLight,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(Icons.shield_rounded, color: UiTheme.primary, size: 40),
                ),
              ),
              const SizedBox(height: 16),
              Center(child: Text('ShieldNet', style: AppTypography.h1.copyWith(color: UiTheme.textPrimary))),
              const SizedBox(height: 4),
              Center(child: Text('Bảo vệ bạn khỏi lừa đảo trực tuyến',
                style: AppTypography.bodyMedium.copyWith(color: UiTheme.textSecondary))),
              const SizedBox(height: 40),

              Text('Đăng nhập', style: AppTypography.h2.copyWith(color: UiTheme.textPrimary)),
              const SizedBox(height: 4),
              Text('Chào mừng trở lại!', style: AppTypography.bodyMedium.copyWith(color: UiTheme.textSecondary)),
              const SizedBox(height: 28),

              _label('Tên đăng nhập'),
              const SizedBox(height: 8),
              TextField(
                controller: _usernameCtrl,
                style: AppTypography.bodyMedium.copyWith(color: UiTheme.textPrimary),
                decoration: UiTheme.inputDecoration('Nhập tên đăng nhập', prefix: Icons.person_outline),
              ),
              const SizedBox(height: 16),

              _label('Mật khẩu'),
              const SizedBox(height: 8),
              TextField(
                controller: _passwordCtrl,
                obscureText: _obscure,
                style: AppTypography.bodyMedium.copyWith(color: UiTheme.textPrimary),
                decoration: UiTheme.inputDecoration('Nhập mật khẩu', prefix: Icons.lock_outline).copyWith(
                  suffixIcon: IconButton(
                    icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility,
                      color: UiTheme.textSecondary, size: 20),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
              ),

              if (_error != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.danger10,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.danger30),
                  ),
                  child: Row(children: [
                    const Icon(Icons.error_outline, color: AppColors.danger, size: 16),
                    const SizedBox(width: 8),
                    Text(_error!, style: AppTypography.bodySmall.copyWith(color: AppColors.danger)),
                  ]),
                ),
              ],

              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const ForgotPasswordScreen())),
                  child: Text('Quên mật khẩu?',
                    style: AppTypography.labelMedium.copyWith(color: UiTheme.primary)),
                ),
              ),

              SizedBox(
                width: double.infinity, height: 52,
                child: ElevatedButton(
                  onPressed: _loading ? null : _login,
                  style: UiTheme.primaryBtn,
                  child: _loading
                    ? const SizedBox(width: 20, height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Đăng nhập'),
                ),
              ),
              const SizedBox(height: 24),

              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text('Chưa có tài khoản? ',
                  style: AppTypography.bodyMedium.copyWith(color: UiTheme.textSecondary)),
                GestureDetector(
                  onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const RegisterScreen())),
                  child: Text('Đăng ký ngay',
                    style: AppTypography.labelMedium.copyWith(color: UiTheme.primary)),
                ),
              ]),
              const SizedBox(height: 12),
              Center(child: Text('demo / 123456 để thử',
                style: AppTypography.bodySmall.copyWith(color: UiTheme.textHint))),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) =>
    Text(text, style: AppTypography.labelMedium.copyWith(color: UiTheme.textSecondary));
}
