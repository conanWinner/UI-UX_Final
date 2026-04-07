import 'package:flutter/material.dart';
import '../../app/theme/typography.dart';
import 'ui_theme.dart';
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
      backgroundColor: UiTheme.bg,
      appBar: AppBar(
        backgroundColor: UiTheme.bgCard, elevation: 0, surfaceTintColor: Colors.transparent,
        title: Text('UI Hub', style: AppTypography.h3.copyWith(color: UiTheme.textPrimary)),
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: UiTheme.border)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _group('Auth', [
            _item(context, 'Login', Icons.login, const LoginScreen()),
            _item(context, 'Register', Icons.person_add_outlined, const RegisterScreen()),
            _item(context, 'Forgot Password', Icons.lock_reset, const ForgotPasswordScreen()),
            _item(context, 'Verify Email', Icons.mark_email_unread_outlined,
              const VerifyEmailScreen(email: 'demo@shieldnet.vn')),
          ]),
          _group('Dashboard', [
            _item(context, 'Dashboard', Icons.dashboard_outlined, const DashboardScreen()),
            _item(context, 'Evaluation List', Icons.list_alt_rounded, const EvaluationListScreen()),
            _item(context, 'Evaluation Detail', Icons.analytics_outlined, const EvaluationDetailScreen()),
          ]),
          _group('Scan', [
            _item(context, 'Single Scan', Icons.search_rounded, const SingleScanScreen()),
            _item(context, 'Result - Safe', Icons.verified_user_rounded, const ScanResultSafeScreen()),
            _item(context, 'Result - Violation', Icons.dangerous_rounded, const ScanResultViolationScreen()),
          ]),
          _group('Profile', [
            _item(context, 'Profile', Icons.person_outline, const ProfileScreen()),
            _item(context, 'Edit Profile', Icons.edit_outlined, const EditProfileScreen()),
            _item(context, 'Change Password', Icons.lock_outline, const ChangePasswordScreen()),
          ]),
          _group('Other', [
            _item(context, 'Feedback', Icons.feedback_outlined, const FeedbackScreen()),
            _item(context, 'Quota', Icons.data_usage_rounded, const QuotaScreen()),
            _item(context, 'Whitelist', Icons.playlist_add_check_rounded, const WhitelistScreen()),
          ]),
        ],
      ),
    );
  }

  Widget _group(String title, List<Widget> items) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 8, left: 4),
        child: Text(title, style: AppTypography.labelSmall.copyWith(
          color: UiTheme.textSecondary, letterSpacing: 1,
        )),
      ),
      Container(
        decoration: UiTheme.cardDecoration,
        child: Column(children: items),
      ),
    ]);
  }

  Widget _item(BuildContext context, String label, IconData icon, Widget screen) {
    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => screen)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(children: [
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(
              color: UiTheme.primaryLight, borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: UiTheme.primary, size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: AppTypography.bodyMedium.copyWith(color: UiTheme.textPrimary))),
          Icon(Icons.arrow_forward_ios, color: UiTheme.textHint, size: 14),
        ]),
      ),
    );
  }
}
