import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';

import '../../../app/theme/color_schemes.dart';
import '../../../app/theme/typography.dart';
import '../../../app/theme/spacing.dart';
import '../../../app/router/app_router.dart';
import '../../../core/services/bubble_service.dart';
import '../../../core/services/onboarding_service.dart';
import '../../../core/services/permission_service.dart';
import '../../app_protection/presentation/screens/app_selection_screen.dart';
import '../../onboarding/presentation/pages/onboarding_screen.dart';
import '../../bubble_protection/presentation/screens/bubble_setup_intro_screen.dart';
import '../../scan/presentation/screens/single_scan_screen.dart';
import '../../scan/presentation/screens/agent_scan_screen.dart';
import '../../scan/presentation/screens/batch_scan_screen.dart';
import '../../scan/presentation/screens/scan_history_screen.dart';
import '../../subscription/presentation/screens/pricing_screen.dart';
import '../../whitelist/presentation/screens/whitelist_screen.dart';
import '../../quota/presentation/screens/quota_screen.dart';
import '../../ui_hub/ui_hub_screen.dart';
import 'widgets/widgets.dart';
class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  bool _isCheckingPermissions = true;
  bool _hasOverlayPermission = false;
  bool _hasUsageStatsPermission = false;
  bool _isBubbleRunning = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshState();
    _requestNotificationPermission();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshState();
    }
  }

  Future<void> _refreshState() async {
    try {
      final overlay = await BubbleService.hasOverlayPermission();
      final usageStats = await BubbleService.hasUsageStatsPermission();
      final running = await BubbleService.isBubbleRunning();
      if (mounted) {
        setState(() {
          _hasOverlayPermission = overlay;
          _hasUsageStatsPermission = usageStats;
          _isBubbleRunning = running;
          _isCheckingPermissions = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isCheckingPermissions = false);
    }
  }

  Future<void> _requestNotificationPermission() async {
    try {
      final hasPermission = await PermissionService.checkNotificationPermission();
      if (hasPermission) return;
      await PermissionService.requestNotificationPermission();
    } catch (e) {
      debugPrint('❌ Error requesting notification permission: $e');
    }
  }

  Future<void> _resetOnboarding(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('home.resetDialog.title'.tr()),
        content: Text('home.resetDialog.content'.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('home.resetDialog.cancel'.tr()),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('home.resetDialog.reset'.tr(), style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      await OnboardingService.resetOnboarding();
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const OnboardingScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.spacing24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Custom Header
              _buildHeader(),

              const SizedBox(height: AppSpacing.spacing24),

              // 2. Dynamic Status Card (Hero Section)
              _buildDynamicStatusCard(),

              const SizedBox(height: AppSpacing.spacing16),

              // 3. Bubble Toggle Card (right below status)
              BubbleControlCard(
                hasOverlayPermission: _hasOverlayPermission,
                hasUsageStatsPermission: _hasUsageStatsPermission,
                isBubbleRunning: _isBubbleRunning,
                isLoading: _isCheckingPermissions,
                onBubbleStateChanged: _refreshState,
              ),

              const SizedBox(height: AppSpacing.spacing32),

              // 4. Quick Check Section (Grid Layout)
              _buildSectionTitle('home.quickCheck.title'.tr()),
              const SizedBox(height: AppSpacing.spacing16),

              Row(
                children: [
                  Expanded(
                    child: _buildModernActionCard(
                      icon: Icons.qr_code_scanner_rounded,
                      title: 'home.quickCheck.qr.title'.tr(),
                      subtitle: 'home.quickCheck.scanImage'.tr(),
                      color: Colors.blue,
                      onTap: () => ImageCheckBottomSheet.show(context),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.spacing16),
                  Expanded(
                    child: _buildModernActionCard(
                      icon: Icons.link_rounded,
                      title: 'home.quickCheck.link.title'.tr(),
                      subtitle: 'home.quickCheck.checkUrl'.tr(),
                      color: Colors.orange,
                      onTap: () => LinkCheckBottomSheet.show(context),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.spacing32),

              // 5. Configuration & History
              _buildSectionTitle('app_protection.configuration'.tr()),
              const SizedBox(height: AppSpacing.spacing16),

              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _buildSettingsListTile(
                      icon: Icons.apps_rounded,
                      iconColor: const Color(0xFF8B5CF6),
                      iconBgColor: const Color(0xFF8B5CF6).withOpacity(0.1),
                      title: 'app_protection.selectApps'.tr(),
                      subtitle: 'app_protection.chooseApps'.tr(),
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const AppSelectionScreen()));
                      },
                    ),
                    Divider(height: 1, color: AppColors.neutral20, indent: 68),
                    _buildSettingsListTile(
                      icon: Icons.history_rounded,
                      iconColor: const Color(0xFFEF4444),
                      iconBgColor: const Color(0xFFEF4444).withOpacity(0.1),
                      title: 'home.dangerousLinksHistory'.tr(),
                      subtitle: 'home.dangerousLinksHistoryDesc'.tr(),
                      onTap: () {
                        AppRouter.navigateToDangerousLinksHistory(context);
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // 6. Scan Tools
              _buildSectionTitle('Công cụ quét'),
              const SizedBox(height: AppSpacing.spacing16),
              Row(children: [
                Expanded(child: _buildModernActionCard(
                  icon: Icons.search_rounded,
                  title: 'Quét domain',
                  subtitle: 'Kiểm tra 1 URL',
                  color: AppColors.primary60,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SingleScanScreen())),
                )),
                const SizedBox(width: AppSpacing.spacing16),
                Expanded(child: _buildModernActionCard(
                  icon: Icons.psychology_rounded,
                  title: 'AI Agent',
                  subtitle: 'Phân tích sâu',
                  color: AppColors.secondary,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AgentScanScreen())),
                )),
              ]),
              const SizedBox(height: AppSpacing.spacing16),
              Row(children: [
                Expanded(child: _buildModernActionCard(
                  icon: Icons.batch_prediction_rounded,
                  title: 'Quét hàng loạt',
                  subtitle: 'Upload file',
                  color: AppColors.info,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BatchScanScreen())),
                )),
                const SizedBox(width: AppSpacing.spacing16),
                Expanded(child: _buildModernActionCard(
                  icon: Icons.history_rounded,
                  title: 'Lịch sử quét',
                  subtitle: 'Kết quả trước',
                  color: AppColors.attention,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ScanHistoryScreen())),
                )),
              ]),

              const SizedBox(height: 32),

              // 7. Quick links
              _buildSectionTitle('Quản lý'),
              const SizedBox(height: AppSpacing.spacing16),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
                ),
                child: Column(children: [
                  _buildSettingsListTile(
                    icon: Icons.playlist_add_check_rounded,
                    iconColor: AppColors.success,
                    iconBgColor: AppColors.success10,
                    title: 'Danh sách trắng',
                    subtitle: 'Domain tin tưởng',
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WhitelistScreen())),
                  ),
                  Divider(height: 1, color: AppColors.neutral20, indent: 68),
                  _buildSettingsListTile(
                    icon: Icons.data_usage_rounded,
                    iconColor: AppColors.primary60,
                    iconBgColor: AppColors.primary10,
                    title: 'Hạn mức sử dụng',
                    subtitle: 'Xem quota còn lại',
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const QuotaScreen())),
                  ),
                  Divider(height: 1, color: AppColors.neutral20, indent: 68),
                  _buildSettingsListTile(
                    icon: Icons.workspace_premium_rounded,
                    iconColor: AppColors.warning,
                    iconBgColor: AppColors.warning10,
                    title: 'Nâng cấp Pro',
                    subtitle: 'Mở khóa tính năng cao cấp',
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PricingScreen())),
                  ),
                ]),
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  // --- Widget Builders ---

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'home.greeting'.tr(),
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.neutral60,
              ),
            ),
            Text(
              'ShieldNet',
              style: AppTypography.h2.copyWith(
                color: AppColors.neutral90,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        Row(
          children: [
            if (kDebugMode)
              IconButton(
                icon: const Icon(Icons.refresh_rounded, color: AppColors.neutral60),
                onPressed: () => _resetOnboarding(context),
              ),
            if (kDebugMode)
              IconButton(
                icon: const Icon(Icons.grid_view_rounded, color: AppColors.neutral60),
                tooltip: 'UI Hub',
                onPressed: () => AppRouter.navigateToUiHub(context),
              ),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.neutral30),
              ),
              child: IconButton(
                icon: const Icon(Icons.settings_outlined, color: AppColors.neutral90),
                onPressed: () {
                  AppRouter.navigateToSettings(context);
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Dynamic Status Card: changes color/text based on bubble state.
  Widget _buildDynamicStatusCard() {
    final bool isProtected = _isBubbleRunning;

    final List<Color> gradientColors = isProtected
        ? [const Color(0xFF22C55E), const Color(0xFF16A34A)]
        : [const Color(0xFFEF4444), const Color(0xFFDC2626)];

    final Color shadowColor = isProtected
        ? const Color(0xFF22C55E).withOpacity(0.3)
        : const Color(0xFFEF4444).withOpacity(0.3);

    final String title = isProtected
        ? 'home.systemProtected'.tr()
        : 'home.systemUnprotected'.tr();

    final String subtitle = isProtected
        ? 'home.systemProtectedSubtitle'.tr()
        : 'home.systemUnprotectedSubtitle'.tr();

    final IconData icon = isProtected
        ? Icons.verified_user_rounded
        : Icons.shield_outlined;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOut,
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: shadowColor,
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 32),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.h4.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: AppTypography.bodyMedium.copyWith(
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: AppTypography.h4.copyWith(
        color: AppColors.neutral90,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildModernActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.neutral20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: AppTypography.bodyLarge.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.neutral90,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.neutral60,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsListTile({
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: iconBgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTypography.bodyLarge.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.neutral90,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.neutral60,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: AppColors.neutral40,
              ),
            ],
          ),
        ),
      ),
    );
  }
}