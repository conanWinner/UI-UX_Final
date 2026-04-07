import 'package:flutter/material.dart';
import '../../../../app/theme/color_schemes.dart';
import '../../../../app/theme/typography.dart';
import '../../../ui_hub/ui_theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _scale = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut));
    _fade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _ctrl, curve: const Interval(0.4, 1.0)));
    _ctrl.forward();
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) Navigator.pushReplacementNamed(context, '/home');
    });
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppGradients.gradientPrimaryLinear,
        ),
        child: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          ScaleTransition(
            scale: _scale,
            child: Container(
              width: 100, height: 100,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(28),
              ),
              child: const Icon(Icons.shield_rounded, color: Colors.white, size: 56),
            ),
          ),
          const SizedBox(height: 20),
          FadeTransition(
            opacity: _fade,
            child: Column(children: [
              Text('ShieldNet', style: AppTypography.h1.copyWith(color: Colors.white, fontSize: 32)),
              const SizedBox(height: 6),
              Text('Bảo vệ bạn khỏi lừa đảo trực tuyến',
                style: AppTypography.bodyMedium.copyWith(color: Colors.white70)),
            ]),
          ),
          const SizedBox(height: 60),
          FadeTransition(
            opacity: _fade,
            child: const SizedBox(
              width: 24, height: 24,
              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
            ),
          ),
        ])),
      ),
    );
  }
}
