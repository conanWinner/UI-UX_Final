import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../app/theme/color_schemes.dart';
import '../../../../app/theme/typography.dart';
import '../../../../app/theme/spacing.dart';
import '../../../../app/theme/shadows.dart';
import '../../../../core/widgets/buttons/primary_button.dart';

/// Features screen - Step 3 of 4: App features
class FeaturesScreen extends StatefulWidget {
  final VoidCallback onContinue;

  const FeaturesScreen({
    super.key,
    required this.onContinue,
  });

  @override
  State<FeaturesScreen> createState() => _FeaturesScreenState();
}

class _FeaturesScreenState extends State<FeaturesScreen>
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
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.spacing24),
          child: Column(
            children: [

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
                    Icons.stars_outlined,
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
                  'onboarding.features.title'.tr(),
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
                    'onboarding.features.description'.tr(),
                    style: AppTypography.bodyLarge.copyWith(
                      color: AppColors.neutral60,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.spacing24),

              // Features grid 2x2 with animation
              SlideTransition(
                position: _slideAnimation,
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: SizedBox(
                    height: 360,
                    child: GridView.count(
                      crossAxisCount: 2,
                      mainAxisSpacing: AppSpacing.spacing16,
                      crossAxisSpacing: AppSpacing.spacing12,
                      childAspectRatio: 1.1,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        _buildFeatureGridCard(
                          Icons.link,
                          'onboarding.features.linkCheck.title'.tr(),
                        ),
                        _buildFeatureGridCard(
                          Icons.message_outlined,
                          'onboarding.features.report.title'.tr(),
                        ),
                        _buildFeatureGridCard(
                          Icons.qr_code_scanner,
                          'onboarding.features.qrCode.title'.tr(),
                        ),
                        _buildFeatureGridCard(
                          Icons.shield,
                          'onboarding.features.appProtection.title'.tr(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const Spacer(),

              // Primary button
              PrimaryButton(
                text: 'button.continue'.tr(),
                onPressed: widget.onContinue,
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: AppSpacing.spacing24),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureGridCard(IconData icon, String title) {
    return Container(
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
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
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
              color: AppColors.primary70,
              size: 24,
            ),
          ),
          const SizedBox(height: AppSpacing.spacing12),
          Text(
            title,
            style: AppTypography.h4.copyWith(
              color: AppColors.neutral90,
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
