import 'package:flutter/material.dart';
import 'package:shieldnet_app/app/theme/color_schemes.dart';
import 'package:shieldnet_app/app/theme/spacing.dart';
import 'package:shieldnet_app/app/theme/shadows.dart';
import 'package:shieldnet_app/app/theme/typography.dart';

/// Feature card with icon container, title, and description
/// Includes tap animation (scale 0.98) and ripple effect
/// Uses design system spacing, radius, and shadows
class AppFeatureCard extends StatefulWidget {
  final IconData icon;
  final String title;
  final String description;
  final VoidCallback? onTap;
  final Color? iconColor;
  final Color? iconBackgroundColor;

  const AppFeatureCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.onTap,
    this.iconColor,
    this.iconBackgroundColor,
  });

  @override
  State<AppFeatureCard> createState() => _AppFeatureCardState();
}

class _AppFeatureCardState extends State<AppFeatureCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: widget.onTap != null ? (_) => setState(() => _isPressed = true) : null,
      onTapUp: widget.onTap != null ? (_) => setState(() => _isPressed = false) : null,
      onTapCancel: widget.onTap != null ? () => setState(() => _isPressed = false) : null,
      onTap: widget.onTap,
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
            boxShadow: AppShadows.shadow1,
          ),
          child: Row(
            children: [
              // Icon container
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: widget.iconBackgroundColor ?? AppColors.primary10,
                  borderRadius: BorderRadius.circular(AppRadius.radiusMedium),
                ),
                child: Icon(
                  widget.icon,
                  color: widget.iconColor ?? AppColors.primary70,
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
                      widget.title,
                      style: AppTypography.h4.copyWith(
                        color: AppColors.neutral90,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.spacing4),
                    Text(
                      widget.description,
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.neutral60,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
