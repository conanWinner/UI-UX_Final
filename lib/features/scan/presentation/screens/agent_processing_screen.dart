import 'package:flutter/material.dart';
import '../../../../app/theme/color_schemes.dart';
import '../../../../app/theme/typography.dart';
import '../../../ui_hub/ui_theme.dart';
import 'agent_result_screen.dart';

class AgentProcessingScreen extends StatefulWidget {
  const AgentProcessingScreen({super.key});
  @override
  State<AgentProcessingScreen> createState() => _AgentProcessingScreenState();
}

class _AgentProcessingScreenState extends State<AgentProcessingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  int _step = 0;
  final _steps = [
    'Đang truy cập website...',
    'Chụp screenshot...',
    'Phân tích nội dung văn bản...',
    'Phân tích hình ảnh...',
    'Tổng hợp kết quả...',
  ];

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 1))..repeat();
    _runSteps();
  }

  void _runSteps() async {
    for (int i = 0; i < _steps.length; i++) {
      await Future.delayed(const Duration(milliseconds: 800));
      if (mounted) setState(() => _step = i);
    }
    await Future.delayed(const Duration(milliseconds: 600));
    if (mounted) Navigator.pushReplacement(context,
      MaterialPageRoute(builder: (_) => const AgentResultScreen()));
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            // Animated icon
            RotationTransition(
              turns: _ctrl,
              child: Container(
                width: 88, height: 88,
                decoration: BoxDecoration(
                  gradient: AppGradients.gradientPrimaryLinear, shape: BoxShape.circle,
                ),
                child: const Icon(Icons.psychology_rounded, color: Colors.white, size: 44),
              ),
            ),
            const SizedBox(height: 32),
            Text('AI đang phân tích', style: AppTypography.h2.copyWith(color: UiTheme.textPrimary)),
            const SizedBox(height: 8),
            Text('nhathuoclongchau.com.vn',
              style: AppTypography.bodyMedium.copyWith(color: UiTheme.textSecondary)),
            const SizedBox(height: 40),

            // Steps
            Container(
              padding: const EdgeInsets.all(16),
              decoration: UiTheme.cardDecoration,
              child: Column(children: List.generate(_steps.length, (i) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(children: [
                  Container(
                    width: 24, height: 24,
                    decoration: BoxDecoration(
                      color: i < _step ? UiTheme.success
                        : i == _step ? UiTheme.primary
                        : UiTheme.border,
                      shape: BoxShape.circle,
                    ),
                    child: Center(child: i < _step
                      ? const Icon(Icons.check, color: Colors.white, size: 14)
                      : i == _step
                        ? const SizedBox(width: 12, height: 12,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : Text('${i + 1}', style: AppTypography.labelSmall.copyWith(color: UiTheme.textHint))),
                  ),
                  const SizedBox(width: 12),
                  Text(_steps[i], style: AppTypography.bodyMedium.copyWith(
                    color: i <= _step ? UiTheme.textPrimary : UiTheme.textHint)),
                ]),
              ))),
            ),
            const SizedBox(height: 32),
            Text('Quá trình này có thể mất 30-60 giây',
              style: AppTypography.bodySmall.copyWith(color: UiTheme.textHint)),
          ]),
        ),
      ),
    );
  }
}
