import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../app/theme/color_schemes.dart';
import '../../../../app/theme/typography.dart';
import '../../../../app/theme/spacing.dart';
import '../../../../core/services/bubble_service.dart';

class PermissionsScreen extends StatefulWidget {
  const PermissionsScreen({super.key});

  @override
  State<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends State<PermissionsScreen>
    with WidgetsBindingObserver {
  bool _hasOverlay = false;
  bool _hasUsageStats = false;
  bool _loading = true;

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

  // Re-check when user returns from system settings — không set _loading=true để tránh flicker
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_loading) _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    final results = await Future.wait([
      BubbleService.hasOverlayPermission(),
      BubbleService.hasUsageStatsPermission(),
    ]);
    if (mounted) {
      setState(() {
        _hasOverlay = results[0];
        _hasUsageStats = results[1];
        _loading = false;
      });
    }
  }

  Future<void> _requestOverlay() async {
    await BubbleService.requestOverlayPermission();
  }

  Future<void> _requestUsageStats() async {
    await BubbleService.requestUsageStatsPermission();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text('settings.advanced.permissions'.tr()),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.neutral90),
          onPressed: () => Navigator.of(context).pop(),
        ),
        titleTextStyle: AppTypography.h3.copyWith(
          color: AppColors.neutral90,
          fontWeight: FontWeight.w600,
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary60))
          : ListView(
              padding: const EdgeInsets.all(AppSpacing.spacing24),
              children: [
                // Info banner
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primary60.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.primary60.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.info_outline,
                          color: AppColors.primary60, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Các quyền này cần thiết để ShieldNet có thể hiển thị bubble bảo vệ và theo dõi ứng dụng đang chạy.',
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.primary60,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSpacing.spacing16),

                // Permissions list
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
                      _PermissionTile(
                        icon: Icons.layers_outlined,
                        iconColor: const Color(0xFF6366F1),
                        title: 'Hiển thị trên ứng dụng khác',
                        subtitle:
                            'Cho phép bubble bảo vệ nổi trên màn hình khi dùng app khác.',
                        granted: _hasOverlay,
                        onGrant: _requestOverlay,
                        onRevoke: () => BubbleService.openOverlaySettings(),
                      ),
                      Divider(
                          height: 1,
                          indent: 20,
                          endIndent: 20,
                          color: AppColors.neutral20),
                      _PermissionTile(
                        icon: Icons.bar_chart_outlined,
                        iconColor: const Color(0xFF10B981),
                        title: 'Truy cập dữ liệu sử dụng',
                        subtitle:
                            'Cho phép phát hiện ứng dụng đang chạy để hiển thị bubble đúng lúc.',
                        granted: _hasUsageStats,
                        onGrant: _requestUsageStats,
                        onRevoke: () => BubbleService.openUsageAccessSettings(),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSpacing.spacing16),

                Text(
                  '* Nhấn toggle để cấp quyền. Khi tắt, bạn sẽ được chuyển thẳng đến trang cài đặt hệ thống tương ứng.',
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.neutral60,
                    height: 1.5,
                  ),
                ),
              ],
            ),
    );
  }
}

class _PermissionTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool granted;
  final VoidCallback onGrant;
  final VoidCallback onRevoke;

  const _PermissionTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.granted,
    required this.onGrant,
    required this.onRevoke,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.bodyLarge.copyWith(
                    color: AppColors.neutral90,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.neutral60,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Nhấn ON → xin quyền, nhấn OFF → mở thẳng system settings để tắt
          GestureDetector(
            onTap: granted ? onRevoke : onGrant,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 50,
              height: 28,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: granted ? AppColors.primary60 : AppColors.neutral30,
              ),
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 250),
                alignment:
                    granted ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.all(3),
                  width: 22,
                  height: 22,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 4,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
