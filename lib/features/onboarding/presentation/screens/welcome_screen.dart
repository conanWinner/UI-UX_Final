import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../../app/theme/color_schemes.dart';
import '../../../../app/theme/typography.dart';
import '../../../../app/theme/spacing.dart';
import '../../../../app/theme/shadows.dart';
import '../../../../core/widgets/buttons/primary_button.dart';

/// Welcome screen - Step 1 of onboarding
class WelcomeScreen extends StatefulWidget {
  final VoidCallback onContinue;

  const WelcomeScreen({
    super.key,
    required this.onContinue,
  });

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.2, 1.0, curve: Curves.easeOut),
      ),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 10),

            // Hero icon - 90x90 with gradient background
            FadeTransition(
              opacity: _fadeAnimation,
              child: Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.primary10,
                      AppColors.primary20,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.radiusXXLarge),
                ),
                child: const Icon(
                  Icons.shield_outlined,
                  size: 48,
                  color: AppColors.primary70,
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.spacing32),

            // Title - display1 style
            FadeTransition(
              opacity: _fadeAnimation,
              child: Text(
                'onboarding.welcome.title'.tr(),
                style: AppTypography.display1.copyWith(
                  color: AppColors.neutral90,
                ),
                textAlign: TextAlign.center,
              ),
            ),

            const SizedBox(height: AppSpacing.spacing12),

            // Subtitle - bodyLarge style
            FadeTransition(
              opacity: _fadeAnimation,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  'onboarding.welcome.description'.tr(),
                  style: AppTypography.bodyLarge.copyWith(
                    color: AppColors.neutral60,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),

            const Spacer(),

            // Primary button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.spacing24),
              child: PrimaryButton(
                text: 'button.continue'.tr(),
                onPressed: widget.onContinue,
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: AppSpacing.spacing24),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureCard(IconData icon, String title, String description) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.spacing24),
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
          // Icon container - 48x48 with primary10 background
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primary10,
              borderRadius: BorderRadius.circular(AppRadius.radiusMedium),
            ),
            child: Icon(
              icon,
              size: 24,
              color: AppColors.primary70,
            ),
          ),
          const SizedBox(width: AppSpacing.spacing16),
          // Feature text
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.h4.copyWith(
                    color: AppColors.neutral90,
                  ),
                ),
                const SizedBox(height: AppSpacing.spacing4),
                Text(
                  description,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.neutral60,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
