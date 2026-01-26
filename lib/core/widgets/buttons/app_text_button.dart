import 'package:flutter/material.dart';
import 'package:shieldnet_app/app/theme/color_schemes.dart';
import 'package:shieldnet_app/app/theme/typography.dart';

/// Text button wrapper with consistent styling
/// Uses design system colors and typography
class AppTextButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final EdgeInsetsGeometry? padding;

  const AppTextButton({
    super.key,
    required this.text,
    this.onPressed,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary60,
        textStyle: AppTypography.labelLarge,
        padding: padding,
      ),
      child: Text(text),
    );
  }
}
