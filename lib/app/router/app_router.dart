// lib/app/router/app_router.dart
// Purpose: Define app routes and route generation logic.
// How to use: Use `AppRouter` to navigate between pages; integrate with Router/GoRouter/AutoRoute as needed.

import 'package:flutter/material.dart';
import '../../features/link_scanner/presentation/screens/link_scanner_settings_screen.dart';
import '../../features/link_scanner/presentation/screens/dangerous_links_history_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';

class AppRouter {
  // Route names
  static const String linkScannerSettings = '/link-scanner-settings';
  static const String dangerousLinksHistory = '/dangerous-links-history';
  static const String settings = '/settings';
  
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    // Example switch on route name
    switch (settings.name) {
      case linkScannerSettings:
        return MaterialPageRoute(
          builder: (_) => const LinkScannerSettingsScreen(),
          settings: settings,
        );
      case dangerousLinksHistory:
        return MaterialPageRoute(
          builder: (_) => const DangerousLinksHistoryScreen(),
          settings: settings,
        );
      case AppRouter.settings:
        return MaterialPageRoute(
          builder: (_) => const SettingsScreen(),
          settings: settings,
        );
      default:
        return MaterialPageRoute(
          builder: (_) => const _NotFoundPage(),
        );
    }
  }
  
  // Helper methods for navigation
  static Future<void> navigateToLinkScannerSettings(BuildContext context) {
    return Navigator.pushNamed(context, linkScannerSettings);
  }
  
  static Future<void> navigateToDangerousLinksHistory(BuildContext context) {
    return Navigator.pushNamed(context, dangerousLinksHistory);
  }
  
  static Future<void> navigateToSettings(BuildContext context) {
    return Navigator.pushNamed(context, settings);
  }
}

class _NotFoundPage extends StatelessWidget {
  const _NotFoundPage();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text('Page not found'),
      ),
    );
  }
}
