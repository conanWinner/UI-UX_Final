import 'package:flutter/material.dart';
import '../../../../app/theme/color_schemes.dart';
import '../../../../app/theme/typography.dart';
import '../../../ui_hub/ui_theme.dart';
import '../../../auth/presentation/screens/login_screen.dart';
import 'change_password_screen.dart';
import 'edit_profile_screen.dart';
import '../../../feedback/presentation/screens/feedback_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: AppBar(
        backgroundColor: UiTheme.bgCard, elevation: 0, surfaceTintColor: Colors.transparent,
        title: Text('Tài khoản', style: AppTypography.h3.copyWith(color: UiTheme.textPrimary)),
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: UiTheme.border)),
      ),
      body: SingleChildScrollView(
        child: Column(children: [
          // Avatar
          Container(
            color: UiTheme.bgCard,
            padding: const EdgeInsets.all(24),
            child: Column(children: [
              Stack(children: [
                Container(
                  width: 80, height: 80,
                  decoration: BoxDecoration(
                    gradient: AppGradients.gradientPrimaryLinear, shape: BoxShape.circle,
                  ),
                  child: Center(child: Text('ND',
                    style: AppTypography.h2.copyWith(color: Colors.white))),
                ),
                Positioned(bottom: 0, right: 0,
                  child: GestureDetector(
                    onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const EditProfileScreen())),
                    child: Container(
                      width: 26, height: 26,
                      decoration: const BoxDecoration(color: UiTheme.primary, shape: BoxShape.circle),
                      child: const Icon(Icons.edit, color: Colors.white, size: 13),
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: 12),
              Text('Nguyễn Văn Demo', style: AppTypography.h3.copyWith(color: UiTheme.textPrimary)),
              const SizedBox(height: 4),
              Text('demo@shieldnet.vn',
                style: AppTypography.bodyMedium.copyWith(color: UiTheme.textSecondary)),
              const SizedBox(height: 8),
              UiTheme.badge('Người dùng thường', UiTheme.primary),
            ]),
          ),
          const SizedBox(height: 8),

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
          const SizedBox(height: 20),

          _section('Tài khoản', [
            _item(context, Icons.person_outline, 'Chỉnh sửa thông tin',
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EditProfileScreen()))),
            _item(context, Icons.lock_outline, 'Đổi mật khẩu',
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChangePasswordScreen()))),
          ]),
          const SizedBox(height: 8),
          _section('Hỗ trợ', [
            _item(context, Icons.feedback_outlined, 'Gửi phản hồi',
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FeedbackScreen()))),
            _item(context, Icons.help_outline, 'Trung tâm hỗ trợ', () {}),
            _item(context, Icons.description_outlined, 'Điều khoản sử dụng', () {}),
            _item(context, Icons.privacy_tip_outlined, 'Chính sách bảo mật', () {}),
          ]),
          const SizedBox(height: 8),
          _section('Ứng dụng', [
            _item(context, Icons.info_outline, 'Về ShieldNet v1.2.0', () {}),
          ]),
          const SizedBox(height: 16),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              width: double.infinity, height: 52,
              child: OutlinedButton.icon(
                onPressed: () => _showLogout(context),
                icon: const Icon(Icons.logout, size: 20),
                label: const Text('Đăng xuất'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: UiTheme.danger,
                  side: BorderSide(color: UiTheme.danger),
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

  Widget _statBox(String value, String label) => Container(
    padding: const EdgeInsets.symmetric(vertical: 14),
    decoration: UiTheme.cardDecoration,
    child: Column(children: [
      Text(value, style: AppTypography.h3.copyWith(color: UiTheme.textPrimary)),
      const SizedBox(height: 2),
      Text(label, style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary)),
    ]),
  );

  Widget _section(String title, List<Widget> items) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 8),
        child: Text(title, style: AppTypography.labelSmall.copyWith(color: UiTheme.textSecondary)),
      ),
      Container(
        decoration: UiTheme.cardDecoration,
        child: Column(children: items),
      ),
    ]),
  );

  Widget _item(BuildContext context, IconData icon, String label, VoidCallback onTap) =>
    InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(children: [
          Icon(icon, color: UiTheme.textSecondary, size: 20),
          const SizedBox(width: 14),
          Expanded(child: Text(label, style: AppTypography.bodyMedium.copyWith(color: UiTheme.textPrimary))),
          Icon(Icons.arrow_forward_ios, color: UiTheme.textHint, size: 14),
        ]),
      ),
    );

  void _showLogout(BuildContext context) {
    showDialog(context: context, builder: (_) => AlertDialog(
      backgroundColor: UiTheme.bgCard,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text('Đăng xuất', style: AppTypography.h3.copyWith(color: UiTheme.textPrimary)),
      content: Text('Bạn có chắc muốn đăng xuất không?',
        style: AppTypography.bodyMedium.copyWith(color: UiTheme.textSecondary)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context),
          child: Text('Hủy', style: AppTypography.labelMedium.copyWith(color: UiTheme.textSecondary))),
        ElevatedButton(
          onPressed: () => Navigator.pushAndRemoveUntil(context,
            MaterialPageRoute(builder: (_) => const LoginScreen()), (r) => false),
          style: ElevatedButton.styleFrom(backgroundColor: UiTheme.danger, foregroundColor: Colors.white),
          child: const Text('Đăng xuất'),
        ),
      ],
    ));
  }
}
