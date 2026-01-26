import 'package:flutter/material.dart';
import 'package:shieldnet_app/app/theme/color_schemes.dart';
import 'package:shieldnet_app/app/theme/spacing.dart';
import 'package:shieldnet_app/app/theme/shadows.dart';

/// Bottom sheet with rounded top corners and handle indicator
/// Uses radiusXLarge for corners and shadow4 for elevation
class AppBottomSheet extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final bool showHandle;

  const AppBottomSheet({
    super.key,
    required this.child,
    this.padding,
    this.showHandle = true,
  });

  /// Show the bottom sheet with this widget
  static Future<T?> show<T>({
    required BuildContext context,
    required Widget child,
    EdgeInsetsGeometry? padding,
    bool showHandle = true,
    bool isDismissible = true,
    bool enableDrag = true,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isDismissible: isDismissible,
      enableDrag: enableDrag,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => AppBottomSheet(
        padding: padding,
        showHandle: showHandle,
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.neutral0,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.radiusXLarge),
        ),
        boxShadow: AppShadows.shadow4,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle indicator
          if (showHandle)
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(
                vertical: AppSpacing.spacing12,
              ),
              decoration: BoxDecoration(
                color: AppColors.neutral40,
                borderRadius: BorderRadius.circular(AppRadius.radiusFull),
              ),
            ),
          // Content
          Padding(
            padding: padding ??
                const EdgeInsets.fromLTRB(
                  AppSpacing.spacing24,
                  0,
                  AppSpacing.spacing24,
                  AppSpacing.spacing24,
                ),
            child: child,
          ),
        ],
      ),
    );
  }
}
