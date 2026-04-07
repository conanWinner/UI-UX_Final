import 'package:flutter/material.dart';
import '../../features/link_scanner/presentation/screens/link_scanner_settings_screen.dart';
import '../../features/history/presentation/threat_history_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/ui_hub/ui_hub_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/scan/presentation/screens/single_scan_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/quota/presentation/screens/quota_screen.dart';
import '../../features/whitelist/presentation/screens/whitelist_screen.dart';
import '../../features/feedback/presentation/screens/feedback_screen.dart';

class AppRouter {
  // Route names
  static const String linkScannerSettings = '/link-scanner-settings';
  static const String dangerousLinksHistory = '/dangerous-links-history';
  static const String settings = '/settings';
  static const String uiHub = '/ui-hub';
  static const String login = '/login';
  static const String dashboard = '/dashboard';
  static const String singleScan = '/scan/single';
  static const String profile = '/profile';
  static const String quota = '/quota';
  static const String whitelist = '/whitelist';
  static const String feedback = '/feedback';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case linkScannerSettings:
        return MaterialPageRoute(builder: (_) => const LinkScannerSettingsScreen(), settings: settings);
      case dangerousLinksHistory:
        return MaterialPageRoute(builder: (_) => const ThreatHistoryScreen(), settings: settings);
      case AppRouter.settings:
        return MaterialPageRoute(builder: (_) => const SettingsScreen(), settings: settings);
      case uiHub:
        return MaterialPageRoute(builder: (_) => const UiHubScreen(), settings: settings);
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen(), settings: settings);
      case dashboard:
        return MaterialPageRoute(builder: (_) => const DashboardScreen(), settings: settings);
      case singleScan:
        return MaterialPageRoute(builder: (_) => const SingleScanScreen(), settings: settings);
      case profile:
        return MaterialPageRoute(builder: (_) => const ProfileScreen(), settings: settings);
      case quota:
        return MaterialPageRoute(builder: (_) => const QuotaScreen(), settings: settings);
      case whitelist:
        return MaterialPageRoute(builder: (_) => const WhitelistScreen(), settings: settings);
      case feedback:
        return MaterialPageRoute(builder: (_) => const FeedbackScreen(), settings: settings);
      default:
        return MaterialPageRoute(builder: (_) => const _NotFoundPage());
    }
  }

  // Helper methods for navigation
  static Future<void> navigateToLinkScannerSettings(BuildContext context) =>
      Navigator.pushNamed(context, linkScannerSettings);
  static Future<void> navigateToDangerousLinksHistory(BuildContext context) =>
      Navigator.pushNamed(context, dangerousLinksHistory);
  static Future<void> navigateToSettings(BuildContext context) =>
      Navigator.pushNamed(context, AppRouter.settings);
  static Future<void> navigateToUiHub(BuildContext context) =>
      Navigator.pushNamed(context, uiHub);
  static Future<void> navigateToDashboard(BuildContext context) =>
      Navigator.pushNamed(context, dashboard);
  static Future<void> navigateToSingleScan(BuildContext context) =>
      Navigator.pushNamed(context, singleScan);
  static Future<void> navigateToProfile(BuildContext context) =>
      Navigator.pushNamed(context, profile);
  static Future<void> navigateToQuota(BuildContext context) =>
      Navigator.pushNamed(context, quota);
  static Future<void> navigateToWhitelist(BuildContext context) =>
      Navigator.pushNamed(context, whitelist);
  static Future<void> navigateToFeedback(BuildContext context) =>
      Navigator.pushNamed(context, feedback);
}

class _NotFoundPage extends StatelessWidget {
  const _NotFoundPage();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Text('Page not found')),
    );
  }
}
