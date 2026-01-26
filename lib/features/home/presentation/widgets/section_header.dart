import 'package:flutter/material.dart';

import '../../../../app/theme/color_schemes.dart';
import '../../../../app/theme/typography.dart';
import '../../../../app/theme/spacing.dart';

/// Reusable section header for consistent typography across home page
class SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final EdgeInsetsGeometry? padding;

  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? const EdgeInsets.only(bottom: AppSpacing.spacing16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTypography.h3.copyWith(
              color: AppColors.neutral90,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: AppSpacing.spacing4),
            Text(
              subtitle!,
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.neutral60,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
