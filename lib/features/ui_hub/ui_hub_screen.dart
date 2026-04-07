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
import '../scan/presentation/screens/agent_scan_screen.dart';
import '../scan/presentation/screens/agent_result_screen.dart';
import '../scan/presentation/screens/batch_scan_screen.dart';
import '../scan/presentation/screens/batch_result_screen.dart';
import '../scan/presentation/screens/scan_history_screen.dart';
import '../scan/presentation/screens/report_domain_screen.dart';
import '../profile/presentation/screens/profile_screen.dart';
import '../profile/presentation/screens/edit_profile_screen.dart';
import '../profile/presentation/screens/change_password_screen.dart';
import '../feedback/presentation/screens/feedback_screen.dart';
import '../quota/presentation/screens/quota_screen.dart';
import '../whitelist/presentation/screens/whitelist_screen.dart';
import '../notifications/presentation/screens/notifications_screen.dart';
import '../keywords/presentation/screens/keywords_screen.dart';
import '../error_states/presentation/screens/error_screens.dart';
import '../subscription/presentation/screens/pricing_screen.dart';
import '../subscription/presentation/screens/payment_screen.dart';
import '../subscription/presentation/screens/payment_success_screen.dart';
import '../subscription/presentation/screens/manage_subscription_screen.dart';
import '../subscription/presentation/screens/cancel_subscription_screen.dart';
import '../subscription/presentation/screens/upgrade_prompt_screen.dart';
import '../settings_ui/presentation/screens/settings_screens.dart';
import '../splash/presentation/screens/splash_screen.dart';
import '../empty_states/presentation/screens/empty_state_screens.dart';
import '../scan/presentation/screens/scan_result_warning_screen.dart';
import '../scan/presentation/screens/scan_result_fake_screen.dart';
import '../scan/presentation/screens/agent_processing_screen.dart';
import '../scan/presentation/screens/batch_processing_screen.dart';
import '../misc/presentation/screens/misc_screens.dart';
import '../misc/presentation/screens/help_screens.dart';
import '../misc/presentation/screens/profile_extra_screens.dart';
import '../misc/presentation/screens/domain_extra_screens.dart';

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
            _item(context, 'Result - Warning (21)', Icons.newspaper_rounded, const ScanResultWarningScreen()),
            _item(context, 'Result - Fake (22)', Icons.content_copy_rounded, const ScanResultFakeScreen()),
            _item(context, 'AI Agent Scan', Icons.psychology_rounded, const AgentScanScreen()),
            _item(context, 'AI Agent Processing', Icons.hourglass_top_rounded, const AgentProcessingScreen()),
            _item(context, 'AI Agent Result', Icons.analytics_rounded, const AgentResultScreen()),
            _item(context, 'Batch Scan', Icons.batch_prediction_rounded, const BatchScanScreen()),
            _item(context, 'Batch Processing', Icons.pending_rounded, const BatchProcessingScreen()),
            _item(context, 'Batch Result', Icons.list_alt_rounded, const BatchResultScreen()),
            _item(context, 'Scan History', Icons.history_rounded, const ScanHistoryScreen()),
            _item(context, 'Report Domain', Icons.flag_outlined, const ReportDomainScreen()),
          ]),
          _group('Subscription', [
            _item(context, 'Pricing', Icons.workspace_premium_rounded, const PricingScreen()),
            _item(context, 'Payment', Icons.payment_rounded, const PaymentScreen(yearly: false)),
            _item(context, 'Payment Success', Icons.check_circle_rounded, const PaymentSuccessScreen()),
            _item(context, 'Manage Subscription', Icons.manage_accounts_rounded, const ManageSubscriptionScreen()),
            _item(context, 'Cancel Subscription', Icons.cancel_rounded, const CancelSubscriptionScreen()),
            _item(context, 'Upgrade Prompt', Icons.lock_rounded, const UpgradePromptScreen()),
          ]),
          _group('Settings', [
            _item(context, 'Language', Icons.language_rounded, const LanguageSettingsScreen()),
            _item(context, 'Notifications Settings', Icons.notifications_outlined, const NotificationSettingsScreen()),
            _item(context, 'Privacy', Icons.privacy_tip_outlined, const PrivacySettingsScreen()),
            _item(context, 'About App', Icons.info_outline, const AboutAppScreen()),
            _item(context, 'Terms of Service', Icons.description_outlined, const TermsScreen()),
            _item(context, 'Privacy Policy', Icons.policy_outlined, const PrivacyPolicyScreen()),
          ]),
          _group('Profile', [
            _item(context, 'Profile', Icons.person_outline, const ProfileScreen()),
            _item(context, 'Edit Profile', Icons.edit_outlined, const EditProfileScreen()),
            _item(context, 'Change Password', Icons.lock_outline, const ChangePasswordScreen()),
            _item(context, 'Profile Stats', Icons.bar_chart_rounded, const ProfileStatsScreen()),
            _item(context, 'Delete Account', Icons.delete_forever_rounded, const DeleteAccountScreen()),
          ]),
          _group('Quản lý', [
            _item(context, 'Feedback', Icons.feedback_outlined, const FeedbackScreen()),
            _item(context, 'Quota', Icons.data_usage_rounded, const QuotaScreen()),
            _item(context, 'Whitelist', Icons.playlist_add_check_rounded, const WhitelistScreen()),
            _item(context, 'Whitelist Detail', Icons.info_outline, const WhitelistDetailScreen()),
            _item(context, 'Notifications', Icons.notifications_outlined, const NotificationsScreen()),
            _item(context, 'Notification Detail', Icons.notifications_active_rounded, const NotificationDetailScreen()),
            _item(context, 'Keywords', Icons.key_rounded, const KeywordsScreen()),
            _item(context, 'Domain Types', Icons.category_rounded, const DomainTypesScreen()),
          ]),
          _group('Misc', [
            _item(context, 'Share Result', Icons.share_rounded, const ShareResultScreen()),
            _item(context, 'App Rating', Icons.star_rounded, const AppRatingScreen()),
            _item(context, 'Search', Icons.manage_search_rounded, const SearchScreen()),
            _item(context, 'Help Center', Icons.help_outline, const HelpCenterScreen()),
            _item(context, 'Contact Support', Icons.headset_mic_rounded, const ContactSupportScreen()),
            _item(context, "What's New", Icons.new_releases_rounded, const WhatsNewScreen()),
            _item(context, 'Referral', Icons.people_rounded, const ReferralScreen()),
          ]),
          _group('Splash & States', [
            _item(context, 'Splash Screen', Icons.play_circle_rounded, const SplashScreen()),
            _item(context, 'Skeleton Loading', Icons.hourglass_empty_rounded, const SkeletonLoadingScreen()),
            _item(context, 'Dashboard Empty', Icons.dashboard_outlined, const DashboardEmptyScreen()),
            _item(context, 'Empty - Scan History', Icons.history_rounded, const EmptyScanHistoryScreen()),
            _item(context, 'Empty - Notifications', Icons.notifications_none_rounded, const EmptyNotificationsScreen()),
            _item(context, 'Empty - Whitelist', Icons.playlist_add_check_rounded, const EmptyWhitelistScreen()),
            _item(context, 'Empty - Keywords', Icons.key_rounded, const EmptyKeywordsScreen()),
            _item(context, 'Empty - Search', Icons.search_off_rounded, const EmptySearchScreen()),
          ]),
          _group('Error States', [
            _item(context, 'No Internet', Icons.wifi_off_rounded, const NoInternetScreen()),
            _item(context, 'Server Error (500)', Icons.cloud_off_rounded, const ServerErrorScreen()),
            _item(context, 'Session Expired', Icons.lock_clock_rounded, const SessionExpiredScreen()),
            _item(context, 'Rate Limit', Icons.hourglass_empty_rounded, const RateLimitScreen()),
            _item(context, 'Not Found (404)', Icons.search_off_rounded, const NotFoundScreen()),
            _item(context, 'Maintenance', Icons.construction_rounded, const MaintenanceScreen()),
          ]),
        ],
      ),
    );
  }
            _item(context, 'AI Agent Scan', Icons.psychology_rounded, const AgentScanScreen()),
            _item(context, 'AI Agent Processing', Icons.hourglass_top_rounded, const AgentProcessingScreen()),
            _item(context, 'AI Agent Result', Icons.analytics_rounded, const AgentResultScreen()),
            _item(context, 'Batch Scan', Icons.batch_prediction_rounded, const BatchScanScreen()),
            _item(context, 'Batch Processing', Icons.pending_rounded, const BatchProcessingScreen()),
            _item(context, 'Batch Result', Icons.list_alt_rounded, const BatchResultScreen()),
            _item(context, 'Scan History', Icons.history_rounded, const ScanHistoryScreen()),
            _item(context, 'Report Domain', Icons.flag_outlined, const ReportDomainScreen()),
          ]),
          _group('Subscription', [
            _item(context, 'Pricing', Icons.workspace_premium_rounded, const PricingScreen()),
            _item(context, 'Payment', Icons.payment_rounded, const PaymentScreen(yearly: false)),
            _item(context, 'Payment Success', Icons.check_circle_rounded, const PaymentSuccessScreen()),
            _item(context, 'Manage Subscription', Icons.manage_accounts_rounded, const ManageSubscriptionScreen()),
            _item(context, 'Cancel Subscription', Icons.cancel_rounded, const CancelSubscriptionScreen()),
            _item(context, 'Upgrade Prompt', Icons.lock_rounded, const UpgradePromptScreen()),
          ]),
          _group('Settings', [
            _item(context, 'Language', Icons.language_rounded, const LanguageSettingsScreen()),
            _item(context, 'Notifications Settings', Icons.notifications_outlined, const NotificationSettingsScreen()),
            _item(context, 'Privacy', Icons.privacy_tip_outlined, const PrivacySettingsScreen()),
            _item(context, 'About App', Icons.info_outline, const AboutAppScreen()),
            _item(context, 'Terms of Service', Icons.description_outlined, const TermsScreen()),
            _item(context, 'Privacy Policy', Icons.policy_outlined, const PrivacyPolicyScreen()),
          ]),
          _group('Error States', [
            _item(context, 'No Internet', Icons.wifi_off_rounded, const NoInternetScreen()),
            _item(context, 'Server Error (500)', Icons.cloud_off_rounded, const ServerErrorScreen()),
            _item(context, 'Session Expired', Icons.lock_clock_rounded, const SessionExpiredScreen()),
            _item(context, 'Rate Limit', Icons.hourglass_empty_rounded, const RateLimitScreen()),
            _item(context, 'Not Found (404)', Icons.search_off_rounded, const NotFoundScreen()),
            _item(context, 'Maintenance', Icons.construction_rounded, const MaintenanceScreen()),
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
