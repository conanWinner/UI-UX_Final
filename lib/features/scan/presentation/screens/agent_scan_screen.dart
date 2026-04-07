import 'package:flutter/material.dart';
import '../../../../app/theme/color_schemes.dart';
import '../../../../app/theme/typography.dart';
import '../../../ui_hub/ui_theme.dart';
import 'agent_processing_screen.dart';

class AgentScanScreen extends StatefulWidget {
  const AgentScanScreen({super.key});
  @override
  State<AgentScanScreen> createState() => _AgentScanScreenState();
}

class _AgentScanScreenState extends State<AgentScanScreen> {
  final _ctrl = TextEditingController();
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: UiTheme.appBar(context, 'AI Agent Analysis'),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.secondary10.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.secondary20),
            ),
            child: Row(children: [
              const Icon(Icons.psychology_rounded, color: AppColors.secondary, size: 20),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Phân tích sâu bằng AI', style: AppTypography.labelMedium.copyWith(color: AppColors.secondary)),
                const SizedBox(height: 2),
                Text('Giới hạn 2 lần/ngày. AI sẽ phân tích nội dung, screenshot và báo cáo chi tiết.',
                  style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary)),
              ])),
            ]),
          ),
          const SizedBox(height: 24),

          Text('URL cần phân tích', style: AppTypography.labelMedium.copyWith(color: UiTheme.textSecondary)),
          const SizedBox(height: 8),
          TextField(
            controller: _ctrl,
            style: AppTypography.bodyMedium.copyWith(color: UiTheme.textPrimary),
            onChanged: (_) => setState(() {}),
            decoration: UiTheme.inputDecoration('https://example.com', prefix: Icons.link_rounded),
          ),
          const SizedBox(height: 20),

          Container(
            padding: const EdgeInsets.all(12),
            decoration: UiTheme.sectionDecoration,
            child: Row(children: [
              const Icon(Icons.data_usage_rounded, color: AppColors.secondary, size: 18),
              const SizedBox(width: 10),
              Text('Hạn mức AI: ', style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary)),
              Text('1/2 còn lại', style: AppTypography.labelMedium.copyWith(color: AppColors.secondary)),
            ]),
          ),
          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity, height: 52,
            child: ElevatedButton.icon(
              onPressed: _loading ? null : () async {
                setState(() => _loading = true);
                await Future.delayed(const Duration(milliseconds: 300));
                setState(() => _loading = false);
                if (mounted) Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const AgentProcessingScreen()));
              },
              icon: _loading
                ? const SizedBox(width: 18, height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.psychology_rounded, size: 20),
              label: Text(_loading ? 'Đang khởi động...' : 'Phân tích với AI'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.secondary, foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(height: 28),

          Text('Tính năng AI Agent phân tích:', style: AppTypography.labelMedium.copyWith(color: UiTheme.textSecondary)),
          const SizedBox(height: 12),
          ...[
            ('Phân tích nội dung văn bản', Icons.article_outlined),
            ('Chụp và phân tích screenshot', Icons.screenshot_monitor_rounded),
            ('Báo cáo chi tiết với bằng chứng', Icons.fact_check_outlined),
            ('Điểm tin cậy 0-10', Icons.score_rounded),
          ].map((e) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(children: [
              Container(
                width: 32, height: 32,
                decoration: BoxDecoration(color: UiTheme.primaryLight, borderRadius: BorderRadius.circular(8)),
                child: Icon(e.$2, color: UiTheme.primary, size: 16),
              ),
              const SizedBox(width: 12),
              Text(e.$1, style: AppTypography.bodyMedium.copyWith(color: UiTheme.textPrimary)),
            ]),
          )),
        ]),
      ),
    );
  }
}

class AgentScanScreen extends StatefulWidget {
  const AgentScanScreen({super.key});
  @override
  State<AgentScanScreen> createState() => _AgentScanScreenState();
}

class _AgentScanScreenState extends State<AgentScanScreen> {
  final _ctrl = TextEditingController();
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: UiTheme.appBar(context, 'AI Agent Analysis'),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Info banner
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.secondary10.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.secondary20),
            ),
            child: Row(children: [
              const Icon(Icons.psychology_rounded, color: AppColors.secondary, size: 20),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Phân tích sâu bằng AI', style: AppTypography.labelMedium.copyWith(color: AppColors.secondary)),
                const SizedBox(height: 2),
                Text('Giới hạn 2 lần/ngày. AI sẽ phân tích nội dung, screenshot và báo cáo chi tiết.',
                  style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary)),
              ])),
            ]),
          ),
          const SizedBox(height: 24),

          Text('URL cần phân tích', style: AppTypography.labelMedium.copyWith(color: UiTheme.textSecondary)),
          const SizedBox(height: 8),
          TextField(
            controller: _ctrl,
            style: AppTypography.bodyMedium.copyWith(color: UiTheme.textPrimary),
            onChanged: (_) => setState(() {}),
            decoration: UiTheme.inputDecoration('https://example.com', prefix: Icons.link_rounded),
          ),
          const SizedBox(height: 20),

          // Quota indicator
          Container(
            padding: const EdgeInsets.all(12),
            decoration: UiTheme.sectionDecoration,
            child: Row(children: [
              const Icon(Icons.data_usage_rounded, color: AppColors.secondary, size: 18),
              const SizedBox(width: 10),
              Text('Hạn mức AI: ', style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary)),
              Text('1/2 còn lại', style: AppTypography.labelMedium.copyWith(color: AppColors.secondary)),
            ]),
          ),
          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity, height: 52,
            child: ElevatedButton.icon(
              onPressed: _loading ? null : () async {
                setState(() => _loading = true);
                await Future.delayed(const Duration(seconds: 2));
                setState(() => _loading = false);
                if (mounted) Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const AgentResultScreen()));
              },
              icon: _loading
                ? const SizedBox(width: 18, height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.psychology_rounded, size: 20),
              label: Text(_loading ? 'Đang phân tích...' : 'Phân tích với AI'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.secondary, foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(height: 28),

          Text('Tính năng AI Agent phân tích:', style: AppTypography.labelMedium.copyWith(color: UiTheme.textSecondary)),
          const SizedBox(height: 12),
          ...[
            ('Phân tích nội dung văn bản', Icons.article_outlined),
            ('Chụp và phân tích screenshot', Icons.screenshot_monitor_rounded),
            ('Báo cáo chi tiết với bằng chứng', Icons.fact_check_outlined),
            ('Điểm tin cậy 0-10', Icons.score_rounded),
          ].map((e) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(children: [
              Container(
                width: 32, height: 32,
                decoration: BoxDecoration(color: UiTheme.primaryLight, borderRadius: BorderRadius.circular(8)),
                child: Icon(e.$2, color: UiTheme.primary, size: 16),
              ),
              const SizedBox(width: 12),
              Text(e.$1, style: AppTypography.bodyMedium.copyWith(color: UiTheme.textPrimary)),
            ]),
          )),
        ]),
      ),
    );
  }
}
