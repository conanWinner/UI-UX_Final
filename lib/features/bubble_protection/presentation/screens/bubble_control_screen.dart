import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../app/theme/color_schemes.dart';
import '../../../../app/theme/spacing.dart';
import '../../../../app/theme/shadows.dart'; // Giả định có file này
import '../../../../app/theme/typography.dart';
import '../../../../core/services/bubble_service.dart';
import '../../../../core/widgets/buttons/primary_button.dart';
import '../../../app_protection/presentation/screens/app_selection_screen.dart';

class BubbleControlScreen extends StatefulWidget {
  const BubbleControlScreen({super.key});

  @override
  State<BubbleControlScreen> createState() => _BubbleControlScreenState();
}

class _BubbleControlScreenState extends State<BubbleControlScreen> {
  bool _isBubbleActive = false;
  bool _isLoading = false;
  bool _isCheckingPermissions = true;
  bool _hasOverlayPermission = false;
  bool _hasAccessibilityPermission = false;
  bool _isRequestingPermission = false;

  @override
  void initState() {
    super.initState();
    _checkPermissions();
    _checkBubbleStatus();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Refresh status when returning to this screen
    _checkBubbleStatus();
  }

  Future<void> _checkBubbleStatus() async {
    final isRunning = await BubbleService.isBubbleRunning();
    if (mounted) {
      setState(() => _isBubbleActive = isRunning);
      debugPrint('🔍 Bubble service status: ${isRunning ? "RUNNING" : "STOPPED"}');
    }
  }

  Future<void> _checkPermissions() async {
    setState(() => _isCheckingPermissions = true);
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

  Future<void> _requestOverlayPermission() async {
    setState(() => _isRequestingPermission = true);
    try {
      await BubbleService.requestOverlayPermission();
      await Future.delayed(const Duration(milliseconds: 600));
      final overlay = await BubbleService.hasOverlayPermission();
      if (mounted) {
        setState(() {
          _hasOverlayPermission = overlay;
          _isRequestingPermission = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isRequestingPermission = false);
    }
  }

  Future<void> _requestAccessibilityPermission() async {
    setState(() => _isRequestingPermission = true);
    try {
      await BubbleService.requestAccessibilityPermission();
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('home.advanced.setup.permission.title'.tr()),
          content: Text('home.advanced.setup.permission.subtitle'.tr()),
          actions: [
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                final access = await BubbleService.hasAccessibilityPermission();
                if (mounted) {
                  setState(() {
                    _hasAccessibilityPermission = access;
                    _isRequestingPermission = false;
                  });
                }
              },
              child: Text('button.continue'.tr()),
            ),
          ],
        ),
      );
    } catch (e) {
      if (mounted) setState(() => _isRequestingPermission = false);
    }
  }

  Future<void> _syncProtectedApps() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final protectedApps = prefs.getStringList('protectedApps') ?? [];
      await BubbleService.setProtectedApps(protectedApps);
    } catch (e) {
      debugPrint('Error syncing protected apps: $e');
    }
  }

  Future<void> _toggleBubble() async {
    setState(() => _isLoading = true);

    try {
      if (_isBubbleActive) {
        await BubbleService.stopBubble();
        if (mounted) {
          setState(() => _isBubbleActive = false);
          _showToast('bubble.control.toast.stopped'.tr(), AppColors.neutral60);
        }
      } else {
        if (!_hasOverlayPermission) await _requestOverlayPermission();
        if (!_hasAccessibilityPermission) await _requestAccessibilityPermission();

        if (!_hasOverlayPermission || !_hasAccessibilityPermission) {
          if (mounted) _showToast('snackbar.permissionsIncomplete'.tr(), AppColors.danger);
          return;
        }

        await _syncProtectedApps();
        await BubbleService.startBubble();
        
        if (mounted) {
          setState(() => _isBubbleActive = true);
          _showToast('bubble.control.toast.started'.tr(), AppColors.success);
        }
      }
    } catch (e) {
      if (mounted) _showToast('bubble.control.toast.error'.tr(), AppColors.danger);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showToast(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool missingPermissions = !_hasOverlayPermission || !_hasAccessibilityPermission;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA), // Nền xám nhạt hiện đại
      appBar: AppBar(
        backgroundColor: Colors.transparent, // AppBar trong suốt
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0,2))
              ]
            ),
            child: const Icon(Icons.arrow_back, color: Colors.black87, size: 20),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'bubble.control.title'.tr(),
          style: AppTypography.h4.copyWith(
            color: AppColors.neutral90,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.spacing24, vertical: AppSpacing.spacing12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. MAIN CONTROL CARD
              _buildControlCard(),

              const SizedBox(height: AppSpacing.spacing24),

              // 2. PERMISSION CHECKLIST (Chỉ hiện khi thiếu quyền)
              if (!_isCheckingPermissions && missingPermissions) ...[
                _buildSectionHeader('common.status.setupRequired'.tr()),
                const SizedBox(height: AppSpacing.spacing12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppRadius.radiusLarge),
                    border: Border.all(color: AppColors.danger.withOpacity(0.3)),
                  ),
                  child: Column(
                    children: [
                       _buildPermissionItem(
                        title: 'permissions.overlay.title'.tr(),
                        isGranted: _hasOverlayPermission,
                        onTap: _requestOverlayPermission,
                      ),
                      const Divider(height: 24),
                      _buildPermissionItem(
                        title: 'permissions.accessibility.title'.tr(),
                        isGranted: _hasAccessibilityPermission,
                        onTap: _requestAccessibilityPermission,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.spacing24),
              ],

              // 3. SETTINGS & APPS (Chỉ hiện khi đủ quyền)
              if (!_isCheckingPermissions && !missingPermissions) ...[
                 _buildSectionHeader('app_protection.configuration'.tr()),
                 const SizedBox(height: AppSpacing.spacing12),
                 _buildSettingsTile(
                   icon: Icons.apps_rounded,
                   title: 'home.advanced.selectApps'.tr(),
                   subtitle: 'app_protection.chooseApps'.tr(),
                   onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AppSelectionScreen())),
                 ),
                 const SizedBox(height: AppSpacing.spacing24),
              ],

              // 4. INFO SECTION
              _buildSectionHeader('bubble.control.howItWorks.title'.tr()),
              const SizedBox(height: AppSpacing.spacing12),
              
              // Sử dụng Grid hoặc Row cho thẻ Info để tiết kiệm diện tích
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _buildMiniInfoCard(Icons.touch_app, 'bubble.control.howItWorks.tap.title'.tr(), 'bubble.control.howItWorks.tap.description'.tr())),
                  const SizedBox(width: 12),
                  Expanded(child: _buildMiniInfoCard(Icons.drag_indicator, 'bubble.control.howItWorks.move.title'.tr(), 'bubble.control.howItWorks.move.description'.tr())),
                  const SizedBox(width: 12),
                  Expanded(child: _buildMiniInfoCard(Icons.security, 'bubble.control.howItWorks.scan.title'.tr(), 'bubble.control.howItWorks.scan.description'.tr())),
                ],
              ),

              const SizedBox(height: AppSpacing.spacing32),
              
              // 5. PRIVACY NOTE
              Center(
                child: Text(
                  'bubble.control.privacy.note'.tr(),
                  style: AppTypography.bodySmall.copyWith(color: AppColors.neutral60),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: AppSpacing.spacing24),
            ],
          ),
        ),
      ),
    );
  }

  // --- WIDGET BUILDERS ---

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: AppTypography.h4.copyWith(
        color: AppColors.neutral90,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildControlCard() {
    final activeColor = AppColors.success;
    final inactiveColor = AppColors.neutral40;
    final currentColor = _isBubbleActive ? activeColor : inactiveColor;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: currentColor.withOpacity(0.15),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // Animated Pulse Ring
          AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            height: 120,
            width: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(
                color: currentColor.withOpacity(0.2),
                width: 4,
              ),
              boxShadow: [
                 BoxShadow(
                  color: currentColor.withOpacity(_isBubbleActive ? 0.4 : 0.0),
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Center(
              child: Container(
                height: 90,
                width: 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: currentColor.withOpacity(0.1),
                ),
                child: Icon(
                  Icons.shield_rounded,
                  size: 48,
                  color: currentColor,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          
          Text(
             _isBubbleActive ? 'common.status.protectionActive'.tr() : 'common.status.protectionInactive'.tr(),
             style: AppTypography.h3.copyWith(color: AppColors.neutral90),
          ),
          const SizedBox(height: 8),
          Text(
             _isBubbleActive 
                 ? 'bubble.control.description.active'.tr() 
                 : 'bubble.control.description.inactive'.tr(),
             style: AppTypography.bodyMedium.copyWith(color: AppColors.neutral60),
             textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: 24),

          // Main Button
          SizedBox(
            width: 200,
            child: PrimaryButton(
              text: _isBubbleActive 
                  ? 'bubble.control.button.stop'.tr().toUpperCase() 
                  : 'bubble.control.button.start'.tr().toUpperCase(),
              // Logic cũ: disable nếu loading hoặc (đang tắt && thiếu quyền)
              onPressed: _isLoading || (!_isBubbleActive && (!_hasOverlayPermission || !_hasAccessibilityPermission)) 
                  ? null 
                  : _toggleBubble,
              isLoading: _isLoading,
              // backgroundColor: _isBubbleActive ? AppColors.neutral20 : AppColors.primary70,
              // textColor: _isBubbleActive ? AppColors.danger : Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionItem({
    required String title,
    required bool isGranted,
    required VoidCallback onTap,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isGranted ? AppColors.success.withOpacity(0.1) : AppColors.danger.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            isGranted ? Icons.check : Icons.priority_high_rounded,
            size: 16,
            color: isGranted ? AppColors.success : AppColors.danger,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.neutral90,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        if (!isGranted)
          TextButton(
            onPressed: _isRequestingPermission ? null : onTap,
            child: Text('common.buttons.allow'.tr(), style: TextStyle(fontWeight: FontWeight.bold)),
          ),
      ],
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.neutral30),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primary10,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: AppColors.primary70, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTypography.bodyLarge.copyWith(fontWeight: FontWeight.bold)),
                    Text(subtitle, style: AppTypography.bodySmall.copyWith(color: AppColors.neutral60)),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.neutral40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMiniInfoCard(IconData icon, String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.primary60, size: 28),
          const SizedBox(height: 8),
          Text(title, style: AppTypography.labelLarge.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text(subtitle, style: AppTypography.labelSmall.copyWith(color: AppColors.neutral60), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}