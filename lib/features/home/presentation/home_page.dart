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
import '../../bubble_protection/presentation/screens/bubble_control_screen.dart';
import '../../onboarding/presentation/pages/onboarding_screen.dart';
import '../../bubble_protection/presentation/screens/bubble_setup_intro_screen.dart';
import 'widgets/widgets.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  bool _isCheckingPermissions = true;
  bool _hasOverlayPermission = false;
  bool _hasAccessibilityPermission = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkPermissions();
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
      _checkPermissions();
    }
  }

  Future<void> _checkPermissions() async {
    try {
      final overlay = await BubbleService.hasOverlayPermission();
      final access = await BubbleService.hasAccessibilityPermission();
      if (mounted) {
        setState(() {
          _hasOverlayPermission = overlay;
          _hasAccessibilityPermission = access;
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
    // Sử dụng màu nền hơi xám nhẹ để các thẻ (Card) màu trắng nổi bật hơn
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

              // 2. Status Card (Hero Section)
              _buildStatusCard(),

              const SizedBox(height: AppSpacing.spacing32),

              // 3. Quick Check Section (Grid Layout)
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

              // 4. Link Scanner Section
              _buildSectionTitle('link_scanner.title'.tr()),
              const SizedBox(height: AppSpacing.spacing16),

              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Link Scanner Settings
                    // Material(
                    //   color: Colors.transparent,
                    //   child: InkWell(
                    //     onTap: () {
                    //       AppRouter.navigateToLinkScannerSettings(context);
                    //     },
                    //     borderRadius: const BorderRadius.only(
                    //       topLeft: Radius.circular(20),
                    //       topRight: Radius.circular(20),
                    //     ),
                    //     child: Padding(
                    //       padding: const EdgeInsets.all(20),
                    //       child: Row(
                    //         children: [
                    //           Container(
                    //             padding: const EdgeInsets.all(12),
                    //             decoration: BoxDecoration(
                    //               color: AppColors.primary60.withValues(alpha: 0.1),
                    //               borderRadius: BorderRadius.circular(12),
                    //             ),
                    //             child: Icon(
                    //               Icons.link_rounded,
                    //               color: AppColors.primary60,
                    //               size: 24,
                    //             ),
                    //           ),
                    //           const SizedBox(width: 16),
                    //           Expanded(
                    //             child: Column(
                    //               crossAxisAlignment: CrossAxisAlignment.start,
                    //               children: [
                    //                 Text(
                    //                   'link_scanner.title'.tr(),
                    //                   style: AppTypography.bodyLarge.copyWith(
                    //                     fontWeight: FontWeight.bold,
                    //                     color: AppColors.neutral90,
                    //                   ),
                    //                 ),
                    //                 const SizedBox(height: 4),
                    //                 Text(
                    //                   'Google Search Protection',
                    //                   style: AppTypography.bodySmall.copyWith(
                    //                     color: AppColors.neutral60,
                    //                   ),
                    //                 ),
                    //               ],
                    //             ),
                    //           ),
                    //           Container(
                    //             padding: const EdgeInsets.symmetric(
                    //               horizontal: 12,
                    //               vertical: 6,
                    //             ),
                    //             decoration: BoxDecoration(
                    //               color: AppColors.success.withValues(alpha: 0.1),
                    //               borderRadius: BorderRadius.circular(12),
                    //             ),
                    //             child: Text(
                    //               'home.status.ready'.tr(),
                    //               style: AppTypography.labelSmall.copyWith(
                    //                 color: AppColors.success,
                    //                 fontWeight: FontWeight.w600,
                    //               ),
                    //             ),
                    //           ),
                    //           const SizedBox(width: 8),
                    //           Icon(
                    //             Icons.arrow_forward_ios,
                    //             size: 16,
                    //             color: AppColors.neutral40,
                    //           ),
                    //         ],
                    //       ),
                    //     ),
                    //   ),
                    // ),
                    
                    // // Divider
                    // Container(
                    //   height: 1,
                    //   margin: const EdgeInsets.symmetric(horizontal: 20),
                    //   color: AppColors.neutral20,
                    // ),
                    
                    // Dangerous Links History
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          AppRouter.navigateToDangerousLinksHistory(context);
                        },
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(20),
                          bottomRight: Radius.circular(20),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.red.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(
                                      Icons.history_rounded,
                                      color: Colors.red,
                                      size: 24,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'home.dangerousLinksHistory'.tr(),
                                          style: AppTypography.bodyLarge.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.neutral90,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'home.dangerousLinksHistoryDesc'.tr(),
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
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.spacing32),

              // 5. Bubble Control Section (Full Width)
              _buildSectionTitle('bubble.section.title'.tr()),
              const SizedBox(height: AppSpacing.spacing16),

              // Bọc BubbleControlCard cũ trong Container đẹp hơn nếu widget cũ chưa đẹp
              // Hoặc sử dụng trực tiếp nếu nó đã được style tốt.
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
                child: BubbleControlCard(
                  hasOverlayPermission: _hasOverlayPermission,
                  hasAccessibilityPermission: _hasAccessibilityPermission,
                  isLoading: _isCheckingPermissions,
                  onTap: () => _navigateToBubbleControl(context),
                ),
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
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.neutral30),
              ),
              child: IconButton(
                icon: const Icon(Icons.settings_outlined, color: AppColors.neutral90),
                onPressed: () {
                  // Navigate to main settings screen
                  AppRouter.navigateToSettings(context);
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatusCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary70, AppColors.primary50], // Dùng màu brand
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary50.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.shield_outlined, color: Colors.white, size: 32),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'home.systemProtected'.tr(),
                  style: AppTypography.h4.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 4),
                Text(
                  'home.subtitle'.tr(),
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

  void _navigateToBubbleControl(BuildContext context) async {
    final hasOverlay = await BubbleService.hasOverlayPermission();
    final hasAccessibility = await BubbleService.hasAccessibilityPermission();

    if (!context.mounted) return;

    if (hasOverlay && hasAccessibility) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const BubbleControlScreen()),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const BubbleSetupIntroScreen()),
      );
    }
  }
}