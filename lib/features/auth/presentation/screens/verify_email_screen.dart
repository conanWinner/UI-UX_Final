import 'package:flutter/material.dart';
import 'login_screen.dart';

class VerifyEmailScreen extends StatelessWidget {
  final String email;
  const VerifyEmailScreen({super.key, required this.email});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 100, height: 100,
                decoration: BoxDecoration(
                  color: const Color(0xFF00E5FF).withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.mark_email_unread_outlined,
                  color: Color(0xFF00E5FF), size: 48),
              ),
              const SizedBox(height: 32),
              const Text('Xác thực email', style: TextStyle(
                color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold,
              )),
              const SizedBox(height: 12),
              Text(
                'Chúng tôi đã gửi email xác thực đến\n$email',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF8892A4), fontSize: 15, height: 1.5),
              ),
              const SizedBox(height: 32),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A2340),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF2A3550)),
                ),
                child: Column(children: [
                  _buildStep(1, 'Mở email của bạn', true),
                  const SizedBox(height: 12),
                  _buildStep(2, 'Tìm email từ ShieldNet', false),
                  const SizedBox(height: 12),
                  _buildStep(3, 'Nhấn vào link xác thực', false),
                  const SizedBox(height: 12),
                  _buildStep(4, 'Quay lại đăng nhập', false),
                ]),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity, height: 52,
                child: ElevatedButton(
                  onPressed: () => Navigator.pushAndRemoveUntil(context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00E5FF),
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Về trang đăng nhập',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () {},
                child: const Text('Gửi lại email xác thực',
                  style: TextStyle(color: Color(0xFF00E5FF))),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep(int num, String text, bool active) {
    return Row(children: [
      Container(
        width: 28, height: 28,
        decoration: BoxDecoration(
          color: active ? const Color(0xFF00E5FF) : const Color(0xFF2A3550),
          shape: BoxShape.circle,
        ),
        child: Center(child: Text('$num', style: TextStyle(
          color: active ? Colors.black : const Color(0xFF8892A4),
          fontSize: 13, fontWeight: FontWeight.bold,
        ))),
      ),
      const SizedBox(width: 12),
      Text(text, style: TextStyle(
        color: active ? Colors.white : const Color(0xFF8892A4), fontSize: 14,
      )),
    ]);
  }
}
