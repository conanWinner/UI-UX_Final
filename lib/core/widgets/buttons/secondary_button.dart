import 'package:flutter/material.dart';
import 'package:shieldnet_app/app/theme/color_schemes.dart';
import 'package:shieldnet_app/app/theme/spacing.dart';
import 'package:shieldnet_app/app/theme/typography.dart';

/// Secondary button with border and transparent background
/// Includes press animation (scale 0.96)
class SecondaryButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final double? width;
  final double height;
  final EdgeInsetsGeometry? margin;

  const SecondaryButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.width,
    this.height = 52,
    this.margin, required Color backgroundColor,
  });

  @override
  State<SecondaryButton> createState() => _SecondaryButtonState();
}

class _SecondaryButtonState extends State<SecondaryButton> {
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
              color: Colors.transparent,
              border: Border.all(
                color: isEnabled ? AppColors.primary60 : AppColors.neutral40,
                width: 2,
              ),
              borderRadius: BorderRadius.circular(AppRadius.radiusMedium),
            ),
            child: Center(
              child: widget.isLoading
                  ? SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.primary60,
                        ),
                      ),
                    )
                  : Text(
                      widget.text,
                      style: AppTypography.labelLarge.copyWith(
                        color: isEnabled
                            ? AppColors.primary60
                            : AppColors.neutral50,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
