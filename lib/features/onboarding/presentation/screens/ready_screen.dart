import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../app/theme/color_schemes.dart';
import '../../../../app/theme/typography.dart';
import '../../../../app/theme/spacing.dart';
import '../../../../core/widgets/buttons/primary_button.dart';

/// Ready screen - Step 4 of 4: Final step
class ReadyScreen extends StatefulWidget {
  final VoidCallback onGetStarted;

  const ReadyScreen({
    super.key,
    required this.onGetStarted,
  });

  @override
  State<ReadyScreen> createState() => _ReadyScreenState();
}

class _ReadyScreenState extends State<ReadyScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.8, curve: Curves.elasticOut),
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
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Success icon with animation - 90x90 with gradient background
                    ScaleTransition(
                      scale: _scaleAnimation,
                      child: FadeTransition(
                        opacity: _fadeAnimation,
                        child: Container(
                          width: 90,
                          height: 90,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                AppColors.success10,
                                AppColors.success20,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(AppRadius.radiusXXLarge),
                          ),
                          child: const Icon(
                            Icons.check_circle_outline,
                            size: 48,
                            color: AppColors.success,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: AppSpacing.spacing48),

                    // Title - display1 style
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: Text(
                        'onboarding.ready.title'.tr(),
                        style: AppTypography.display1.copyWith(
                          color: AppColors.neutral90,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),

                    const SizedBox(height: AppSpacing.spacing16),

                    // Subtitle - bodyLarge style
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: Text(
                        'onboarding.ready.description'.tr(),
                        style: AppTypography.bodyLarge.copyWith(
                          color: AppColors.neutral60,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),

                    const SizedBox(height: AppSpacing.spacing48),

                    // Feature list
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildFeatureItem(
                            Icons.search,
                            'onboarding.ready.features.scan.title'.tr(),
                          ),
                          const SizedBox(height: AppSpacing.spacing12),
                          _buildFeatureItem(
                            Icons.shield_outlined,
                            'onboarding.ready.features.protection.title'.tr(),
                          ),
                          const SizedBox(height: AppSpacing.spacing12),
                          _buildFeatureItem(
                            Icons.campaign_outlined,
                            'onboarding.ready.features.report.title'.tr(),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: AppSpacing.spacing32),

                    // Privacy notice
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: Container(
                        padding: const EdgeInsets.all(AppSpacing.spacing16),
                        decoration: BoxDecoration(
                          color: AppColors.primary10,
                          borderRadius: BorderRadius.circular(AppRadius.radiusMedium),
                          border: Border.all(color: AppColors.primary20),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.privacy_tip_outlined,
                              color: AppColors.primary70,
                              size: 24,
                            ),
                            const SizedBox(width: AppSpacing.spacing12),
                            Expanded(
                              child: Text(
                                'onboarding.ready.privacy'.tr(),
                                style: AppTypography.bodyMedium.copyWith(
                                  color: AppColors.primary90,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Get Started button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.spacing24),
              child: PrimaryButton(
                text: 'onboarding.ready.startButton'.tr(),
                onPressed: widget.onGetStarted,
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: AppSpacing.spacing24),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: AppColors.primary70,
        ),
        const SizedBox(width: AppSpacing.spacing12),
        Text(
          text,
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.neutral70,
          ),
        ),
      ],
    );
  }
}
