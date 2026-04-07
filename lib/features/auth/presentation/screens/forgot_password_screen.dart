import 'package:flutter/material.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailCtrl = TextEditingController();
  bool _loading = false;
  bool _sent = false;

  void _send() async {
    setState(() => _loading = true);
    await Future.delayed(const Duration(seconds: 1));
    setState(() { _loading = false; _sent = true; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      appBar: AppBar(
        backgroundColor: Colors.transparent, elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Quên mật khẩu', style: TextStyle(color: Colors.white)),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: _sent ? _buildSuccess() : _buildForm(),
      ),
    );
  }

  Widget _buildForm() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        width: 64, height: 64,
        decoration: BoxDecoration(
          color: const Color(0xFF00E5FF).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.lock_reset, color: Color(0xFF00E5FF), size: 32),
      ),
      const SizedBox(height: 24),
      const Text('Đặt lại mật khẩu', style: TextStyle(
        color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold,
      )),
      const SizedBox(height: 8),
      const Text('Nhập email đăng ký để nhận link đặt lại mật khẩu.',
        style: TextStyle(color: Color(0xFF8892A4), height: 1.5)),
      const SizedBox(height: 32),
      const Text('Email', style: TextStyle(color: Color(0xFF8892A4), fontSize: 13)),
      const SizedBox(height: 8),
      TextField(
        controller: _emailCtrl,
        keyboardType: TextInputType.emailAddress,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.email_outlined, color: Color(0xFF8892A4), size: 20),
          filled: true, fillColor: const Color(0xFF1A2340),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF2A3550))),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF2A3550))),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF00E5FF))),
          hintText: 'example@email.com',
          hintStyle: const TextStyle(color: Color(0xFF4A5568)),
        ),
      ),
      const SizedBox(height: 32),
      SizedBox(
        width: double.infinity, height: 52,
        child: ElevatedButton(
          onPressed: _loading ? null : _send,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF00E5FF), foregroundColor: Colors.black,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: _loading
            ? const SizedBox(width: 20, height: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
            : const Text('Gửi link đặt lại', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ),
      ),
    ]);
  }

  Widget _buildSuccess() {
    return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(
        width: 100, height: 100,
        decoration: BoxDecoration(
          color: Colors.green.withValues(alpha: 0.1), shape: BoxShape.circle,
        ),
        child: const Icon(Icons.check_circle_outline, color: Colors.green, size: 52),
      ),
      const SizedBox(height: 24),
      const Text('Email đã được gửi!', style: TextStyle(
        color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold,
      )),
      const SizedBox(height: 12),
      Text(
        'Kiểm tra hộp thư ${_emailCtrl.text}\nvà làm theo hướng dẫn.',
        textAlign: TextAlign.center,
        style: const TextStyle(color: Color(0xFF8892A4), height: 1.5),
      ),
      const SizedBox(height: 40),
      SizedBox(
        width: double.infinity, height: 52,
        child: ElevatedButton(
          onPressed: () => Navigator.pop(context),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF00E5FF), foregroundColor: Colors.black,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: const Text('Về đăng nhập', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ),
      ),
      const SizedBox(height: 16),
      TextButton(
        onPressed: () => setState(() => _sent = false),
        child: const Text('Gửi lại', style: TextStyle(color: Color(0xFF00E5FF))),
      ),
    ]);
  }
}
