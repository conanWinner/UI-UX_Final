import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../../../app/theme/color_schemes.dart';
import '../../../../../app/theme/typography.dart';
import '../../../../../app/theme/spacing.dart';
import '../bubble_status_badge.dart';


/// Modern bubble control card with status indicator
class BubbleControlCard extends StatefulWidget {
  final bool hasOverlayPermission;
  final bool hasAccessibilityPermission;
  final bool isLoading;
  final VoidCallback onTap;

  const BubbleControlCard({
    super.key,
    required this.hasOverlayPermission,
    required this.hasAccessibilityPermission,
    required this.isLoading,
    required this.onTap,
  });

  @override
  State<BubbleControlCard> createState() => _BubbleControlCardState();
}

class _BubbleControlCardState extends State<BubbleControlCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final bool isActive = widget.hasOverlayPermission && widget.hasAccessibilityPermission;
    
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.spacing16),
          decoration: BoxDecoration(
            color: AppColors.neutral0,
            borderRadius: BorderRadius.circular(AppRadius.radiusLarge),
            border: Border.all(
              color: AppColors.neutral30,
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              // Icon
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.primary10,
                  borderRadius: BorderRadius.circular(AppRadius.radiusMedium),
                ),
                child: Icon(
                  Icons.bubble_chart_rounded,
                  color: AppColors.primary70,
                  size: 24,
                ),
              ),
              const SizedBox(width: AppSpacing.spacing16),

              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'bubble.quickAccess.title'.tr(),
                      style: AppTypography.h4.copyWith(
                        color: AppColors.neutral90,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.spacing4),
                    Text(
                      'bubble.quickAccess.description'.tr(),
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.neutral60,
                      ),
                    ),
                  ],
                ),
              ),

              // Status badge
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.spacing12,
                      vertical: AppSpacing.spacing4,
                    ),
                    decoration: BoxDecoration(
                      color: isActive ? AppColors.success10 : AppColors.warning10,
                      borderRadius: BorderRadius.circular(AppRadius.radiusFull),
                    ),
                    child: Text(
                      isActive ? 'common.status.active'.tr() : 'common.status.setup'.tr(),
                      style: AppTypography.labelSmall.copyWith(
                        color: isActive ? AppColors.success : AppColors.warning,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.spacing8),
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
    );
  }
}
