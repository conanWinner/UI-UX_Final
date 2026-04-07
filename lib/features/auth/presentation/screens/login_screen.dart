import 'package:flutter/material.dart';
import 'register_screen.dart';
import 'forgot_password_screen.dart';
import '../../mock/auth_mock.dart';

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
      setState(() { _error = 'Tên đăng nhập hoặc mật khẩu không đúng.'; });
    }
    setState(() { _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 32),
              Center(
                child: Container(
                  width: 72, height: 72,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A2340),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(Icons.shield, color: Color(0xFF00E5FF), size: 40),
                ),
              ),
              const SizedBox(height: 24),
              const Center(
                child: Text('ShieldNet', style: TextStyle(
                  color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold,
                )),
              ),
              const Center(
                child: Text('Bảo vệ bạn khỏi lừa đảo trực tuyến',
                  style: TextStyle(color: Color(0xFF8892A4), fontSize: 14)),
              ),
              const SizedBox(height: 48),
              const Text('Đăng nhập', style: TextStyle(
                color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold,
              )),
              const SizedBox(height: 8),
              const Text('Chào mừng trở lại!', style: TextStyle(color: Color(0xFF8892A4))),
              const SizedBox(height: 32),
              _buildField('Tên đăng nhập', _usernameCtrl, Icons.person_outline),
              const SizedBox(height: 16),
              _buildPasswordField(),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
                  ),
                  child: Row(children: [
                    const Icon(Icons.error_outline, color: Colors.red, size: 16),
                    const SizedBox(width: 8),
                    Text(_error!, style: const TextStyle(color: Colors.red, fontSize: 13)),
                  ]),
                ),
              ],
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const ForgotPasswordScreen())),
                  child: const Text('Quên mật khẩu?', style: TextStyle(color: Color(0xFF00E5FF))),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _loading ? null : _login,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00E5FF),
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _loading
                    ? const SizedBox(width: 20, height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                    : const Text('Đăng nhập', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ),
              const SizedBox(height: 24),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Text('Chưa có tài khoản? ', style: TextStyle(color: Color(0xFF8892A4))),
                GestureDetector(
                  onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const RegisterScreen())),
                  child: const Text('Đăng ký ngay', style: TextStyle(
                    color: Color(0xFF00E5FF), fontWeight: FontWeight.bold,
                  )),
                ),
              ]),
              const SizedBox(height: 16),
              const Center(
                child: Text('demo / 123456 để thử', style: TextStyle(color: Color(0xFF4A5568), fontSize: 12)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(String label, TextEditingController ctrl, IconData icon) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(color: Color(0xFF8892A4), fontSize: 13)),
      const SizedBox(height: 8),
      TextField(
        controller: ctrl,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: const Color(0xFF8892A4), size: 20),
          filled: true,
          fillColor: const Color(0xFF1A2340),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF2A3550)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF2A3550)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF00E5FF)),
          ),
          hintText: 'Nhập $label',
          hintStyle: const TextStyle(color: Color(0xFF4A5568)),
        ),
      ),
    ]);
  }

  Widget _buildPasswordField() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Mật khẩu', style: TextStyle(color: Color(0xFF8892A4), fontSize: 13)),
      const SizedBox(height: 8),
      TextField(
        controller: _passwordCtrl,
        obscureText: _obscure,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFF8892A4), size: 20),
          suffixIcon: IconButton(
            icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility,
              color: const Color(0xFF8892A4), size: 20),
            onPressed: () => setState(() => _obscure = !_obscure),
          ),
          filled: true,
          fillColor: const Color(0xFF1A2340),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF2A3550))),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF2A3550))),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF00E5FF))),
          hintText: 'Nhập mật khẩu',
          hintStyle: const TextStyle(color: Color(0xFF4A5568)),
        ),
      ),
    ]);
  }
}
