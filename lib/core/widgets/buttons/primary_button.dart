import 'package:flutter/material.dart';
import 'package:shieldnet_app/app/theme/color_schemes.dart';
import 'package:shieldnet_app/app/theme/spacing.dart';
import 'package:shieldnet_app/app/theme/shadows.dart';
import 'package:shieldnet_app/app/theme/typography.dart';

/// Primary button with gradient background and shadow
/// Includes press animation (scale 0.96)
class PrimaryButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final double? width;
  final double height;
  final EdgeInsetsGeometry? margin;

  const PrimaryButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.width,
    this.height = 52,
    this.margin,
  });

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final isEnabled = widget.onPressed != null && !widget.isLoading;

    return Container(
      width: widget.width,
      height: widget.height,
      margin: widget.margin,
      child: GestureDetector(
        onTapDown: isEnabled ? (_) => setState(() => _isPressed = true) : null,
        onTapUp: isEnabled ? (_) => setState(() => _isPressed = false) : null,
        onTapCancel: isEnabled ? () => setState(() => _isPressed = false) : null,
        onTap: widget.onPressed,
        child: AnimatedScale(
          scale: _isPressed ? 0.96 : 1.0,
          duration: const Duration(milliseconds: 100),
          curve: Curves.easeOut,
          child: Container(
            decoration: BoxDecoration(
              gradient: isEnabled
                  ? AppGradients.gradientPrimaryLinear
                  : LinearGradient(
                      colors: [
                        AppColors.neutral40,
                        AppColors.neutral40,
                      ],
                    ),
              borderRadius: BorderRadius.circular(AppRadius.radiusMedium),
              boxShadow: isEnabled ? AppShadows.shadow2 : null,
            ),
            child: Center(
              child: widget.isLoading
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Text(
                      widget.text,
                      style: AppTypography.labelLarge.copyWith(
                        color: Colors.white,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
