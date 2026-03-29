import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../app/theme/spacing.dart';
import '../../../../core/services/bubble_service.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../core/widgets/buttons/app_text_button.dart';
import '../../../app_protection/presentation/screens/app_selection_screen.dart';
import 'bubble_control_screen.dart';

class BubbleSetupPermissionScreen extends StatefulWidget {
  const BubbleSetupPermissionScreen({super.key});

  @override
  State<BubbleSetupPermissionScreen> createState() =>
      _BubbleSetupPermissionScreenState();
}

class _BubbleSetupPermissionScreenState
    extends State<BubbleSetupPermissionScreen> with WidgetsBindingObserver {
  bool _hasOverlayPermission = false;
  bool _hasUsageStatsPermission = false;
  bool _isRequestingPermission = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkPermissions();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      if (mounted) setState(() => _isRequestingPermission = false);
      _checkPermissions();
    }
  }

  Future<void> _checkPermissions() async {
    try {
      final overlay     = await BubbleService.hasOverlayPermission();
      final usageStats  = await BubbleService.hasUsageStatsPermission();

      final wasComplete = _hasOverlayPermission && _hasUsageStatsPermission;
      final nowComplete = overlay && usageStats;

      setState(() {
        _hasOverlayPermission    = overlay;
        _hasUsageStatsPermission = usageStats;
      });

      if (nowComplete && !wasComplete) {
        await Future.delayed(const Duration(milliseconds: 500));
        if (mounted) _navigateToAppSelection(fromPermissionComplete: true);
      }
    } catch (_) {}
  }

  Future<void> _requestOverlayPermission() async {
    setState(() => _isRequestingPermission = true);
    try {
      await BubbleService.requestOverlayPermission();
      await Future.delayed(const Duration(milliseconds: 600));
      final overlay = await BubbleService.hasOverlayPermission();
      setState(() {
        _hasOverlayPermission    = overlay;
        _isRequestingPermission  = false;
      });
    } catch (_) {
      setState(() => _isRequestingPermission = false);
    }
  }

  Future<void> _requestUsageStatsPermission() async {
    setState(() => _isRequestingPermission = true);
    try {
      await BubbleService.requestUsageStatsPermission();
    } catch (_) {
      if (mounted) setState(() => _isRequestingPermission = false);
    }
  }

  void _navigateToAppSelection({bool fromPermissionComplete = false}) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AppSelectionScreen()),
    ).then((result) {
      if (result == true) {
        if (fromPermissionComplete) {
          _navigateToBubbleControl();
        }
      } else {
        _navigateToBubbleControl();
      }
    });
  }

  void _navigateToBubbleControl() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const BubbleControlScreen()),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final allGranted = _hasOverlayPermission && _hasUsageStatsPermission;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.spacing24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    OnboardingStyleHeader(
                      icon: Icons.verified_user_outlined,
                      title: 'bubble.setup.permission.title'.tr(),
                      subtitle: 'bubble.setup.permission.subtitle'.tr(),
                    ),
                    const SizedBox(height: AppSpacing.spacing32),

                    // Step 1: Overlay Permission
                    PermissionStepCard(
                      stepNumber: 1,
                      title: 'bubble.setup.permission.overlay.title'.tr(),
                      description:
                          'bubble.setup.permission.overlay.description'.tr(),
                      isGranted: _hasOverlayPermission,
                      onRequest: _requestOverlayPermission,
                      buttonText:
                          'bubble.setup.permission.grantButton'.tr(),
                      isLoading: _isRequestingPermission,
                    ),
                    const SizedBox(height: AppSpacing.spacing12),

                    // Step 2: Usage Stats Permission
                    PermissionStepCard(
                      stepNumber: 2,
                      title:
                          'bubble.setup.permission.usageStats.title'.tr(),
                      description:
                          'bubble.setup.permission.usageStats.description'
                              .tr(),
                      isGranted: _hasUsageStatsPermission,
                      onRequest: _requestUsageStatsPermission,
                      buttonText:
                          'bubble.setup.permission.grantButton'.tr(),
                      enabled: _hasOverlayPermission,
                      isLoading: _isRequestingPermission,
                    ),

                    const SizedBox(height: AppSpacing.spacing12),

                    // Info card: Screen Capture
                    Card(
                      color: Colors.blue.shade50,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.info_outline,
                                color: Colors.blue, size: 20),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Khi nhấn giữ bubble lần đầu, ứng dụng sẽ yêu cầu quyền chụp màn hình (Screen Capture) để quét nội dung bằng OCR.',
                                style: TextStyle(
                                    color: Colors.blue.shade800,
                                    fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: AppSpacing.spacing24),
                  ],
                ),
              ),
            ),

            if (!allGranted)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.spacing24),
                child: AppTextButton(
                  text: 'button.skip'.tr(),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
