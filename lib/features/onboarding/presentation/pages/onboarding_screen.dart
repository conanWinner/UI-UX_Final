import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../../app/animations/animations.dart';
import '../../../../app/theme/color_schemes.dart';
import '../../../../app/theme/spacing.dart';
import '../../../../core/services/onboarding_service.dart';
import '../../../home/presentation/home_page.dart';
import '../widgets/step_indicator.dart';
import '../screens/welcome_screen.dart';
import '../screens/features_screen.dart';
import '../screens/ready_screen.dart';

/// Main onboarding screen with 3 steps
/// 1. Welcome - App introduction
/// 2. Security - Privacy & security explanation
/// 3. Ready - Ready to start
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  /// Navigate to next page with slide + fade transition
  void _nextPage() {
    if (_currentPage < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  /// Skip to home screen
  Future<void> _skipOnboarding() async {
    await OnboardingService.completeOnboarding();
    if (mounted) {
      Navigator.of(context).pushReplacement(
        _createSlideRoute(const HomePage()),
      );
    }
  }

  /// Complete onboarding and navigate to home
  Future<void> _completeOnboarding() async {
    await OnboardingService.completeOnboarding();
    if (mounted) {
      Navigator.of(context).pushReplacement(
        _createSlideRoute(const HomePage()),
      );
    }
  }

  /// Create slide + fade page route
  PageRouteBuilder _createSlideRoute(Widget page) {
    return PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOut;

        var tween = Tween(begin: begin, end: end).chain(
          CurveTween(curve: curve),
        );
        var fadeTween = Tween<double>(begin: 0.0, end: 1.0);

        return SlideTransition(
          position: animation.drive(tween),
          child: FadeTransition(
            opacity: animation.drive(fadeTween),
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Subtle animated particles background
          ...List.generate(
            2,
            (i) => AnimatedParticle(
              key: ValueKey('particle_$i'),
              index: i,
              total: 2,
              color: AppColors.primary80.withValues(alpha: 0.03),
            ),
          ),

          // Main content
          Column(
            children: [
              // Progress indicator and skip button
              SafeArea(
                bottom: false,
                child: Stack(
                  children: [
                    StepIndicator(currentStep: _currentPage, totalSteps: 3),
                    // Skip button (top right)
                    if (_currentPage < 2)
                      Positioned(
                        top: AppSpacing.spacing24,
                        right: AppSpacing.spacing24,
                        child: TextButton(
                          onPressed: _skipOnboarding,
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.neutral60,
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.spacing16,
                              vertical: AppSpacing.spacing8,
                            ),
                          ),
                          child: Text(
                            'onboarding.skip'.tr(),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // PageView with slide + fade transition
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(), // Disable swipe
                  onPageChanged: (index) => setState(() => _currentPage = index),
                  children: [
                    WelcomeScreen(onContinue: _nextPage),
                    FeaturesScreen(onContinue: _nextPage),
                    ReadyScreen(onGetStarted: _completeOnboarding),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
