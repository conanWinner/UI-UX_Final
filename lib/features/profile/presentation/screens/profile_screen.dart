import 'package:flutter/material.dart';
import '../../../auth/presentation/screens/login_screen.dart';
import 'change_password_screen.dart';
import 'edit_profile_screen.dart';
import '../../../feedback/presentation/screens/feedback_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0E1A), elevation: 0,
        title: const Text('Tài khoản', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        child: Column(children: [
          // Avatar section
          Container(
            padding: const EdgeInsets.all(24),
            child: Column(children: [
              Stack(children: [
                Container(
                  width: 88, height: 88,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF00E5FF), Color(0xFF0070FF)],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(child: Text('ND',
                    style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold))),
                ),
                Positioned(bottom: 0, right: 0,
                  child: GestureDetector(
                    onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const EditProfileScreen())),
                    child: Container(
                      width: 28, height: 28,
                      decoration: const BoxDecoration(
                        color: Color(0xFF00E5FF), shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.edit, color: Colors.black, size: 14),
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: 12),
              const Text('Nguyễn Văn Demo', style: TextStyle(
                color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold,
              )),
              const SizedBox(height: 4),
              const Text('demo@shieldnet.vn', style: TextStyle(color: Color(0xFF8892A4))),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF00E5FF).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFF00E5FF).withValues(alpha: 0.3)),
                ),
                child: const Text('Người dùng thường', style: TextStyle(color: Color(0xFF00E5FF), fontSize: 12)),
              ),
            ]),
          ),

          // Stats
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(children: [
              Expanded(child: _statBox('248', 'Tổng quét')),
              const SizedBox(width: 12),
              Expanded(child: _statBox('67', 'Vi phạm')),
              const SizedBox(width: 12),
              Expanded(child: _statBox('7', 'Ngày dùng')),
            ]),
          ),
          const SizedBox(height: 24),

          // Menu
          _menuSection('Tài khoản', [
            _menuItem(Icons.person_outline, 'Chỉnh sửa thông tin', () =>
              Navigator.push(context, MaterialPageRoute(builder: (_) => const EditProfileScreen()))),
            _menuItem(Icons.lock_outline, 'Đổi mật khẩu', () =>
              Navigator.push(context, MaterialPageRoute(builder: (_) => const ChangePasswordScreen()))),
          ]),
          const SizedBox(height: 8),
          _menuSection('Hỗ trợ', [
            _menuItem(Icons.feedback_outlined, 'Gửi phản hồi', () =>
              Navigator.push(context, MaterialPageRoute(builder: (_) => const FeedbackScreen()))),
            _menuItem(Icons.help_outline, 'Trung tâm hỗ trợ', () {}),
            _menuItem(Icons.description_outlined, 'Điều khoản sử dụng', () {}),
            _menuItem(Icons.privacy_tip_outlined, 'Chính sách bảo mật', () {}),
          ]),
          const SizedBox(height: 8),
          _menuSection('Ứng dụng', [
            _menuItem(Icons.info_outline, 'Về ShieldNet v1.2.0', () {}),
          ]),
          const SizedBox(height: 16),

          // Logout
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              width: double.infinity, height: 52,
              child: OutlinedButton.icon(
                onPressed: () => _showLogoutDialog(context),
                icon: const Icon(Icons.logout, size: 20),
                label: const Text('Đăng xuất', style: TextStyle(fontSize: 16)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
        ]),
      ),
    );
  }

  Widget _statBox(String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A2340),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2A3550)),
      ),
      child: Column(children: [
        Text(value, style: const TextStyle(
          color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold,
        )),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Color(0xFF8892A4), fontSize: 12)),
      ]),
    );
  }

  Widget _menuSection(String title, List<Widget> items) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(title, style: const TextStyle(color: Color(0xFF8892A4), fontSize: 12)),
        ),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1A2340),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF2A3550)),
          ),
          child: Column(children: items),
        ),
      ]),
    );
  }

  Widget _menuItem(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(children: [
          Icon(icon, color: const Color(0xFF8892A4), size: 20),
          const SizedBox(width: 14),
          Expanded(child: Text(label, style: const TextStyle(color: Colors.white))),
          const Icon(Icons.arrow_forward_ios, color: Color(0xFF4A5568), size: 14),
        ]),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(context: context, builder: (_) => AlertDialog(
      backgroundColor: const Color(0xFF1A2340),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text('Đăng xuất', style: TextStyle(color: Colors.white)),
      content: const Text('Bạn có chắc muốn đăng xuất không?',
        style: TextStyle(color: Color(0xFF8892A4))),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context),
          child: const Text('Hủy', style: TextStyle(color: Color(0xFF8892A4)))),
        ElevatedButton(
          onPressed: () => Navigator.pushAndRemoveUntil(context,
            MaterialPageRoute(builder: (_) => const LoginScreen()), (r) => false),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
          child: const Text('Đăng xuất'),
        ),
      ],
    ));
  }
}
