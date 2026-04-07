import 'package:flutter/material.dart';
import '../auth/presentation/screens/login_screen.dart';
import '../auth/presentation/screens/register_screen.dart';
import '../auth/presentation/screens/forgot_password_screen.dart';
import '../auth/presentation/screens/verify_email_screen.dart';
import '../dashboard/presentation/screens/dashboard_screen.dart';
import '../dashboard/presentation/screens/evaluation_list_screen.dart';
import '../dashboard/presentation/screens/evaluation_detail_screen.dart';
import '../scan/presentation/screens/single_scan_screen.dart';
import '../scan/presentation/screens/scan_result_safe_screen.dart';
import '../scan/presentation/screens/scan_result_violation_screen.dart';
import '../profile/presentation/screens/profile_screen.dart';
import '../profile/presentation/screens/edit_profile_screen.dart';
import '../profile/presentation/screens/change_password_screen.dart';
import '../feedback/presentation/screens/feedback_screen.dart';
import '../quota/presentation/screens/quota_screen.dart';
import '../whitelist/presentation/screens/whitelist_screen.dart';

class UiHubScreen extends StatelessWidget {
  const UiHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0E1A), elevation: 0,
        title: const Text('UI Hub - Mockup Screens', style: TextStyle(color: Colors.white)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _group('Auth', [
            _item(context, 'Login', const LoginScreen()),
            _item(context, 'Register', const RegisterScreen()),
            _item(context, 'Forgot Password', const ForgotPasswordScreen()),
            _item(context, 'Verify Email', const VerifyEmailScreen(email: 'demo@shieldnet.vn')),
          ]),
          _group('Dashboard', [
            _item(context, 'Dashboard', const DashboardScreen()),
            _item(context, 'Evaluation List', const EvaluationListScreen()),
            _item(context, 'Evaluation Detail', const EvaluationDetailScreen()),
          ]),
          _group('Scan', [
            _item(context, 'Single Scan', const SingleScanScreen()),
            _item(context, 'Result - Safe', const ScanResultSafeScreen()),
            _item(context, 'Result - Violation', const ScanResultViolationScreen()),
          ]),
          _group('Profile', [
            _item(context, 'Profile', const ProfileScreen()),
            _item(context, 'Edit Profile', const EditProfileScreen()),
            _item(context, 'Change Password', const ChangePasswordScreen()),
          ]),
          _group('Other', [
            _item(context, 'Feedback', const FeedbackScreen()),
            _item(context, 'Quota', const QuotaScreen()),
            _item(context, 'Whitelist', const WhitelistScreen()),
          ]),
        ],
      ),
    );
  }

  Widget _group(String title, List<Widget> items) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 8, left: 4),
        child: Text(title, style: const TextStyle(
          color: Color(0xFF00E5FF), fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 1,
        )),
      ),
      Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1A2340),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF2A3550)),
        ),
        child: Column(children: items),
      ),
    ]);
  }

  Widget _item(BuildContext context, String label, Widget screen) {
    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => screen)),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(children: [
          const Icon(Icons.phone_android, color: Color(0xFF8892A4), size: 18),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: const TextStyle(color: Colors.white))),
          const Icon(Icons.arrow_forward_ios, color: Color(0xFF4A5568), size: 14),
        ]),
      ),
    );
  }
}
