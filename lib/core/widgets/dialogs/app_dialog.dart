import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:shieldnet_app/app/theme/color_schemes.dart';
import 'package:shieldnet_app/app/theme/spacing.dart';
import 'package:shieldnet_app/app/theme/shadows.dart';

/// Dialog with backdrop blur effect
/// Uses radiusXXLarge for corners and shadow4 for elevation
class AppDialog extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double? width;

  const AppDialog({
    super.key,
    required this.child,
    this.padding,
    this.width,
  });

  /// Show the dialog with this widget
  static Future<T?> show<T>({
    required BuildContext context,
    required Widget child,
    EdgeInsetsGeometry? padding,
    double? width,
    bool barrierDismissible = true,
  }) {
    return showDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      barrierColor: Colors.black.withValues(alpha: 0.5),
      builder: (context) => AppDialog(
        padding: padding,
        width: width,
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
      child: Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.spacing24,
        ),
        child: Container(
          width: width,
          padding: padding ??
              const EdgeInsets.all(AppSpacing.spacing24),
          decoration: BoxDecoration(
            color: AppColors.neutral0,
            borderRadius: BorderRadius.circular(AppRadius.radiusXXLarge),
            boxShadow: AppShadows.shadow4,
          ),
          child: child,
        ),
      ),
    );
  }
}
