import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../../../app/theme/color_schemes.dart';
import '../../../app/theme/typography.dart';
import '../../ui_hub/ui_hub_screen.dart';
import '../../dashboard/presentation/screens/dashboard_screen.dart';
import '../../scan/presentation/screens/single_scan_screen.dart';
import '../../notifications/presentation/screens/notifications_screen.dart';
import '../../profile/presentation/screens/profile_screen.dart';
import 'home_page.dart';

/// Main shell với bottom navigation — kết nối tất cả flow chính
class MainShell extends StatefulWidget {
  final int initialIndex;
  const MainShell({super.key, this.initialIndex = 0});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  final _pages = const [
    HomePage(),
    DashboardScreen(),
    SingleScanScreen(),
    NotificationsScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.neutral30, width: 1)),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, -4)),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _navItem(0, Icons.home_rounded, Icons.home_outlined, 'Trang chủ'),
                _navItem(1, Icons.dashboard_rounded, Icons.dashboard_outlined, 'Dashboard'),
                _scanFab(),
                _navItem(3, Icons.notifications_rounded, Icons.notifications_outlined, 'Thông báo'),
                _navItem(4, Icons.person_rounded, Icons.person_outlined, 'Tài khoản'),
              ],
            ),
          ),
        ),
      ),
      // Debug: UI Hub button
      floatingActionButtonLocation: kDebugMode ? FloatingActionButtonLocation.miniEndTop : null,
    );
  }

  Widget _navItem(int index, IconData activeIcon, IconData inactiveIcon, String label) {
    final active = _currentIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          // Notification badge for notifications tab
          index == 3
            ? Stack(children: [
                Icon(active ? activeIcon : inactiveIcon,
                  color: active ? AppColors.primary60 : AppColors.neutral60, size: 24),
                Positioned(top: 0, right: 0, child: Container(
                  width: 8, height: 8,
                  decoration: BoxDecoration(color: AppColors.danger, shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.5)),
                )),
              ])
            : Icon(active ? activeIcon : inactiveIcon,
                color: active ? AppColors.primary60 : AppColors.neutral60, size: 24),
          const SizedBox(height: 3),
          Text(label, style: AppTypography.labelSmall.copyWith(
            color: active ? AppColors.primary60 : AppColors.neutral60,
            fontWeight: active ? FontWeight.w600 : FontWeight.normal,
          )),
        ]),
      ),
    );
  }

  Widget _scanFab() {
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = 2),
      child: Container(
        width: 56, height: 56,
        decoration: BoxDecoration(
          gradient: AppGradients.gradientPrimaryLinear,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(color: AppColors.primary60.withValues(alpha: 0.4),
              blurRadius: 12, offset: const Offset(0, 4)),
          ],
        ),
        child: const Icon(Icons.search_rounded, color: Colors.white, size: 28),
      ),
    );
  }
}
