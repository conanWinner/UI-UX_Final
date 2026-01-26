import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../app/theme/spacing.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../core/widgets/buttons/primary_button.dart';
import 'bubble_setup_permission_screen.dart';

class BubbleSetupIntroScreen extends StatelessWidget {
  const BubbleSetupIntroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.spacing24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Header with icon, title, and subtitle
                    OnboardingStyleHeader(
                      icon: Icons.bubble_chart_rounded,
                      title: 'bubble.setup.intro.title'.tr(),
                      subtitle: 'bubble.setup.intro.subtitle'.tr(),
                    ),
                    const SizedBox(height: AppSpacing.spacing32),

                    // Privacy feature cards
                    FeatureCard(
                      icon: Icons.lock_outline,
                      text: 'bubble.setup.intro.privacy.secure.description'.tr(),
                    ),
                    const SizedBox(height: AppSpacing.spacing12),
                    FeatureCard(
                      icon: Icons.cloud_off_outlined,
                      text: 'bubble.setup.intro.privacy.noData.description'.tr(),
                    ),
                    const SizedBox(height: AppSpacing.spacing12),
                    FeatureCard(
                      icon: Icons.shield_outlined,
                      text: 'bubble.setup.intro.privacy.privacy.description'.tr(),
                    ),
                    
                    const SizedBox(height: AppSpacing.spacing24),
                  ],
                ),
              ),
            ),

            // Continue button
            Padding(
              padding: const EdgeInsets.all(AppSpacing.spacing24),
              child: PrimaryButton(
                text: 'button.continue'.tr(),
                width: double.infinity,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const BubbleSetupPermissionScreen(),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
