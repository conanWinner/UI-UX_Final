import 'package:flutter/material.dart';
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
    if (!_agreed) {
      setState(() => _error = 'Vui lòng đồng ý với điều khoản sử dụng.');
      return;
    }
    if (_passwordCtrl.text != _confirmCtrl.text) {
      setState(() => _error = 'Mật khẩu xác nhận không khớp.');
      return;
    }
    setState(() { _loading = true; _error = null; });
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) {
      Navigator.pushReplacement(context,
        MaterialPageRoute(builder: (_) => VerifyEmailScreen(email: _emailCtrl.text)));
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Đăng ký', style: TextStyle(color: Colors.white)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Tạo tài khoản mới', style: TextStyle(
              color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold,
            )),
            const SizedBox(height: 4),
            const Text('Điền thông tin để bắt đầu sử dụng ShieldNet',
              style: TextStyle(color: Color(0xFF8892A4))),
            const SizedBox(height: 28),
            Row(children: [
              Expanded(child: _buildField('Họ', _lastNameCtrl, Icons.person_outline)),
              const SizedBox(width: 12),
              Expanded(child: _buildField('Tên', _firstNameCtrl, Icons.person_outline)),
            ]),
            const SizedBox(height: 16),
            _buildField('Tên đăng nhập *', _usernameCtrl, Icons.alternate_email),
            const SizedBox(height: 16),
            _buildField('Email *', _emailCtrl, Icons.email_outlined),
            const SizedBox(height: 16),
            _buildPasswordField('Mật khẩu *', _passwordCtrl, _obscure,
              () => setState(() => _obscure = !_obscure)),
            const SizedBox(height: 16),
            _buildPasswordField('Xác nhận mật khẩu *', _confirmCtrl, _obscureConfirm,
              () => setState(() => _obscureConfirm = !_obscureConfirm)),
            const SizedBox(height: 16),
            _buildPasswordStrength(),
            const SizedBox(height: 16),
            Row(children: [
              Checkbox(
                value: _agreed,
                onChanged: (v) => setState(() => _agreed = v ?? false),
                activeColor: const Color(0xFF00E5FF),
                checkColor: Colors.black,
                side: const BorderSide(color: Color(0xFF2A3550)),
              ),
              Expanded(
                child: RichText(text: const TextSpan(
                  style: TextStyle(color: Color(0xFF8892A4), fontSize: 13),
                  children: [
                    TextSpan(text: 'Tôi đồng ý với '),
                    TextSpan(text: 'Điều khoản sử dụng',
                      style: TextStyle(color: Color(0xFF00E5FF))),
                    TextSpan(text: ' và '),
                    TextSpan(text: 'Chính sách bảo mật',
                      style: TextStyle(color: Color(0xFF00E5FF))),
                  ],
                )),
              ),
            ]),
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
                  Expanded(child: Text(_error!, style: const TextStyle(color: Colors.red, fontSize: 13))),
                ]),
              ),
            ],
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity, height: 52,
              child: ElevatedButton(
                onPressed: _loading ? null : _register,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00E5FF),
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _loading
                  ? const SizedBox(width: 20, height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                  : const Text('Tạo tài khoản', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildPasswordStrength() {
    final pass = _passwordCtrl.text;
    int strength = 0;
    if (pass.length >= 8) strength++;
    if (pass.contains(RegExp(r'[A-Z]'))) strength++;
    if (pass.contains(RegExp(r'[0-9]'))) strength++;
    if (pass.contains(RegExp(r'[!@#\$%^&*]'))) strength++;

    final labels = ['', 'Yếu', 'Trung bình', 'Mạnh', 'Rất mạnh'];
    final colors = [Colors.grey, Colors.red, Colors.orange, Colors.yellow, Colors.green];

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: List.generate(4, (i) => Expanded(
        child: Container(
          height: 4,
          margin: EdgeInsets.only(right: i < 3 ? 4 : 0),
          decoration: BoxDecoration(
            color: i < strength ? colors[strength] : const Color(0xFF2A3550),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ))),
      if (pass.isNotEmpty) ...[
        const SizedBox(height: 4),
        Text('Độ mạnh: ${labels[strength]}',
          style: TextStyle(color: colors[strength], fontSize: 12)),
      ],
    ]);
  }

  Widget _buildField(String label, TextEditingController ctrl, IconData icon) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(color: Color(0xFF8892A4), fontSize: 13)),
      const SizedBox(height: 8),
      TextField(
        controller: ctrl,
        style: const TextStyle(color: Colors.white),
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: const Color(0xFF8892A4), size: 20),
          filled: true, fillColor: const Color(0xFF1A2340),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF2A3550))),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF2A3550))),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF00E5FF))),
          hintText: 'Nhập $label', hintStyle: const TextStyle(color: Color(0xFF4A5568)),
        ),
      ),
    ]);
  }

  Widget _buildPasswordField(String label, TextEditingController ctrl, bool obscure, VoidCallback toggle) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(color: Color(0xFF8892A4), fontSize: 13)),
      const SizedBox(height: 8),
      TextField(
        controller: ctrl, obscureText: obscure,
        style: const TextStyle(color: Colors.white),
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFF8892A4), size: 20),
          suffixIcon: IconButton(
            icon: Icon(obscure ? Icons.visibility_off : Icons.visibility,
              color: const Color(0xFF8892A4), size: 20),
            onPressed: toggle,
          ),
          filled: true, fillColor: const Color(0xFF1A2340),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF2A3550))),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF2A3550))),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF00E5FF))),
          hintText: 'Nhập $label', hintStyle: const TextStyle(color: Color(0xFF4A5568)),
        ),
      ),
    ]);
  }
}
