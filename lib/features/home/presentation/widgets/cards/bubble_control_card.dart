import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../../../app/theme/color_schemes.dart';
import '../../../../../app/theme/typography.dart';
import '../../../../../app/theme/spacing.dart';
import '../../../../../core/services/bubble_service.dart';

/// Redesigned bubble control card with a prominent Toggle Switch.
/// Directly starts/stops the bubble service and handles permissions inline.
class BubbleControlCard extends StatefulWidget {
  final bool hasOverlayPermission;
  final bool hasUsageStatsPermission;
  final bool isBubbleRunning;
  final bool isLoading;
  final VoidCallback? onBubbleStateChanged;

  const BubbleControlCard({
    super.key,
    required this.hasOverlayPermission,
    this.hasUsageStatsPermission = true,
    required this.isBubbleRunning,
    required this.isLoading,
    this.onBubbleStateChanged,
  });

  @override
  State<BubbleControlCard> createState() => _BubbleControlCardState();
}

class _BubbleControlCardState extends State<BubbleControlCard>
    with SingleTickerProviderStateMixin {
  bool _isToggling = false;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    if (!widget.isBubbleRunning) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant BubbleControlCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isBubbleRunning && _pulseController.isAnimating) {
      _pulseController.stop();
      _pulseController.reset();
    } else if (!widget.isBubbleRunning && !_pulseController.isAnimating) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _handleToggle(bool wantOn) async {
    if (_isToggling) return;
    setState(() => _isToggling = true);

    try {
      if (wantOn) {
        // Check permissions first
        if (!widget.hasOverlayPermission) {
          if (!mounted) return;
          _showPermissionBottomSheet(context, isOverlay: true);
          setState(() => _isToggling = false);
          return;
        }
        // Start bubble
        await BubbleService.startBubble();
      } else {
        // Stop bubble
        await BubbleService.stopBubble();
      }
      // Notify parent to refresh state
      widget.onBubbleStateChanged?.call();
    } catch (e) {
      debugPrint('❌ Toggle bubble error: $e');
    } finally {
      if (mounted) setState(() => _isToggling = false);
    }
  }

  void _showPermissionBottomSheet(BuildContext context,
      {required bool isOverlay}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _PermissionBottomSheet(
        hasOverlayPermission: widget.hasOverlayPermission,
        hasUsageStatsPermission: widget.hasUsageStatsPermission,
        onDone: () {
          Navigator.pop(ctx);
          widget.onBubbleStateChanged?.call();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isActive = widget.isBubbleRunning;
    final Color accentColor =
        isActive ? const Color(0xFF22C55E) : const Color(0xFFEF4444);
    final Color bgColor =
        isActive ? const Color(0xFFECFDF5) : const Color(0xFFFEF2F2);
    final Color iconBgColor =
        isActive ? const Color(0xFFDCFCE7) : const Color(0xFFFEE2E2);

    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: isActive ? 1.0 : _pulseAnimation.value,
          child: child,
        );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOut,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: accentColor.withOpacity(0.25),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: accentColor.withOpacity(0.08),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            // Icon
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: iconBgColor,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                isActive
                    ? Icons.shield_rounded
                    : Icons.shield_outlined,
                color: accentColor,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'home.bubbleToggle.title'.tr(),
                    style: AppTypography.bodyLarge.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.neutral90,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'home.bubbleToggle.description'.tr(),
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.neutral60,
                    ),
                  ),
                ],
              ),
            ),

            // Toggle Switch
            _isToggling || widget.isLoading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  )
                : Transform.scale(
                    scale: 1.15,
                    child: Switch.adaptive(
                      value: isActive,
                      onChanged: _handleToggle,
                      activeColor: const Color(0xFF22C55E),
                      activeTrackColor: const Color(0xFF86EFAC),
                      inactiveThumbColor: Colors.white,
                      inactiveTrackColor: const Color(0xFFD1D5DB),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}

// ── Permission Bottom Sheet ──────────────────────────────────────────────────

class _PermissionBottomSheet extends StatefulWidget {
  final bool hasOverlayPermission;
  final bool hasUsageStatsPermission;
  final VoidCallback onDone;

  const _PermissionBottomSheet({
    required this.hasOverlayPermission,
    required this.hasUsageStatsPermission,
    required this.onDone,
  });

  @override
  State<_PermissionBottomSheet> createState() => _PermissionBottomSheetState();
}

class _PermissionBottomSheetState extends State<_PermissionBottomSheet> {
  bool _overlayGranted = false;
  bool _usageStatsGranted = false;

  @override
  void initState() {
    super.initState();
    _overlayGranted = widget.hasOverlayPermission;
    _usageStatsGranted = widget.hasUsageStatsPermission;
  }

  Future<void> _requestOverlay() async {
    try {
      await BubbleService.requestOverlayPermission();
      // Wait a bit for user to grant, then check
      await Future.delayed(const Duration(seconds: 1));
      final granted = await BubbleService.hasOverlayPermission();
      if (mounted) setState(() => _overlayGranted = granted);
    } catch (e) {
      debugPrint('❌ Overlay permission request error: $e');
    }
  }

  Future<void> _requestUsageStats() async {
    try {
      await BubbleService.requestUsageStatsPermission();
      await Future.delayed(const Duration(seconds: 1));
      final granted = await BubbleService.hasUsageStatsPermission();
      if (mounted) setState(() => _usageStatsGranted = granted);
    } catch (e) {
      debugPrint('❌ Usage stats permission request error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 36),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),

          // Icon
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF7ED),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.security_rounded,
              color: Color(0xFFF59E0B),
              size: 32,
            ),
          ),
          const SizedBox(height: 16),

          // Title
          Text(
            'home.bubbleToggle.permissionTitle'.tr(),
            style: AppTypography.h3.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.neutral90,
            ),
          ),
          const SizedBox(height: 24),

          // Overlay permission row
          _buildPermissionRow(
            icon: Icons.layers_rounded,
            title: 'home.bubbleToggle.permissionOverlay'.tr(),
            description: 'home.bubbleToggle.permissionOverlayDesc'.tr(),
            isGranted: _overlayGranted,
            onGrant: _requestOverlay,
          ),
          const SizedBox(height: 16),

          // Usage stats permission row
          _buildPermissionRow(
            icon: Icons.bar_chart_rounded,
            title: 'home.bubbleToggle.permissionUsageStats'.tr(),
            description: 'home.bubbleToggle.permissionUsageStatsDesc'.tr(),
            isGranted: _usageStatsGranted,
            onGrant: _requestUsageStats,
          ),
          const SizedBox(height: 28),

          // Done button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _overlayGranted ? widget.onDone : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF22C55E),
                disabledBackgroundColor: Colors.grey[300],
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: Text(
                'home.bubbleToggle.permissionButton'.tr(),
                style: AppTypography.bodyLarge.copyWith(
                  fontWeight: FontWeight.bold,
                  color: _overlayGranted ? Colors.white : Colors.grey[500],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionRow({
    required IconData icon,
    required String title,
    required String description,
    required bool isGranted,
    required VoidCallback onGrant,
  }) {
    return Material(
      color: isGranted ? const Color(0xFFECFDF5) : const Color(0xFFF9FAFB),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: isGranted ? null : onGrant,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: isGranted
                      ? const Color(0xFFDCFCE7)
                      : const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: isGranted
                      ? const Color(0xFF22C55E)
                      : AppColors.neutral60,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTypography.bodyMedium.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.neutral90,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      description,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.neutral60,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              isGranted
                  ? const Icon(Icons.check_circle_rounded,
                      color: Color(0xFF22C55E), size: 24)
                  : Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF3B82F6),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'common.buttons.enable'.tr(),
                        style: AppTypography.labelSmall.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
