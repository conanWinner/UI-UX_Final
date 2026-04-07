import 'package:flutter/material.dart';
import '../../../../app/theme/typography.dart';
import '../../../ui_hub/ui_theme.dart';
import 'batch_result_screen.dart';

class BatchProcessingScreen extends StatefulWidget {
  const BatchProcessingScreen({super.key});
  @override
  State<BatchProcessingScreen> createState() => _BatchProcessingScreenState();
}

class _BatchProcessingScreenState extends State<BatchProcessingScreen> {
  double _progress = 0;
  int _processed = 0;
  final int _total = 100;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _simulate();
  }

  void _simulate() async {
    for (int i = 1; i <= 10; i++) {
      await Future.delayed(const Duration(milliseconds: 400));
      if (mounted) setState(() {
        _progress = i / 10;
        _processed = i * 10;
      });
    }
    if (mounted) setState(() => _done = true);
    await Future.delayed(const Duration(milliseconds: 500));
    if (mounted) Navigator.pushReplacement(context,
      MaterialPageRoute(builder: (_) => const BatchResultScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: UiTheme.appBar(context, 'Đang xử lý batch'),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          const SizedBox(height: 20),
          // Progress circle
          SizedBox(
            width: 140, height: 140,
            child: Stack(alignment: Alignment.center, children: [
              SizedBox(
                width: 140, height: 140,
                child: CircularProgressIndicator(
                  value: _progress, strokeWidth: 10,
                  backgroundColor: UiTheme.border,
                  valueColor: AlwaysStoppedAnimation(UiTheme.primary),
                ),
              ),
              Column(mainAxisSize: MainAxisSize.min, children: [
                Text('${(_progress * 100).toInt()}%',
                  style: AppTypography.h1.copyWith(color: UiTheme.primary)),
                Text('hoàn thành', style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary)),
              ]),
            ]),
          ),
          const SizedBox(height: 32),

          Text('Đang quét $_processed / $_total domain',
            style: AppTypography.h4.copyWith(color: UiTheme.textPrimary)),
          const SizedBox(height: 8),
          Text('domains_list.csv',
            style: AppTypography.bodyMedium.copyWith(color: UiTheme.textSecondary)),
          const SizedBox(height: 32),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: UiTheme.cardDecoration,
            child: Column(children: [
              _statRow('Đã xử lý', '$_processed', UiTheme.primary),
              _div(),
              _statRow('Còn lại', '${_total - _processed}', UiTheme.textSecondary),
              _div(),
              _statRow('Vi phạm phát hiện', '${(_processed * 0.12).toInt()}', UiTheme.danger),
              _div(),
              _statRow('An toàn', '${(_processed * 0.88).toInt()}', UiTheme.success),
            ]),
          ),
          const Spacer(),

          if (!_done)
            OutlinedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.stop_rounded, size: 18),
              label: const Text('Dừng xử lý'),
              style: OutlinedButton.styleFrom(
                foregroundColor: UiTheme.danger, side: BorderSide(color: UiTheme.danger),
                minimumSize: const Size(double.infinity, 52),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
        ]),
      ),
    );
  }

  Widget _statRow(String l, String v, Color c) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(l, style: AppTypography.bodyMedium.copyWith(color: UiTheme.textSecondary)),
      Text(v, style: AppTypography.labelLarge.copyWith(color: c)),
    ]));
  Widget _div() => Divider(height: 1, color: UiTheme.border, indent: 16, endIndent: 16);
}
