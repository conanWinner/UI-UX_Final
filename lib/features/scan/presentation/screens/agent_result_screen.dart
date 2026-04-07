import 'package:flutter/material.dart';
import '../../../../app/theme/color_schemes.dart';
import '../../../../app/theme/typography.dart';
import '../../../ui_hub/ui_theme.dart';

class AgentResultScreen extends StatelessWidget {
  const AgentResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: UiTheme.appBar(context, 'Kết quả AI Agent',
        actions: [IconButton(icon: Icon(Icons.share_outlined, color: UiTheme.textSecondary), onPressed: () {})]),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Result banner
          Container(
            width: double.infinity, padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: UiTheme.success.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: UiTheme.success.withValues(alpha: 0.2)),
            ),
            child: Column(children: [
              Container(
                width: 64, height: 64,
                decoration: BoxDecoration(color: UiTheme.success.withValues(alpha: 0.12), shape: BoxShape.circle),
                child: Icon(Icons.verified_rounded, color: UiTheme.success, size: 36),
              ),
              const SizedBox(height: 12),
              Text('AN TOÀN', style: AppTypography.h2.copyWith(color: UiTheme.success, letterSpacing: 2)),
              const SizedBox(height: 6),
              Text('nhathuoclongchau.com.vn', style: AppTypography.h4.copyWith(color: UiTheme.textPrimary)),
              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                _scoreChip('Nội dung', 10, UiTheme.success),
                const SizedBox(width: 8),
                _scoreChip('Hình ảnh', 10, UiTheme.success),
              ]),
            ]),
          ),
          const SizedBox(height: 16),

          // Content report
          _reportCard(
            icon: Icons.article_outlined,
            title: 'Báo cáo nội dung',
            color: UiTheme.primary,
            analysis: 'Website là nền tảng chính thức của Nhà thuốc FPT Long Châu, một chuỗi nhà thuốc uy tín tại Việt Nam.',
            evidence: [
              'Thông tin giấy phép rõ ràng: 146/GP-BVHTTDL',
              'Logo và thương hiệu chính thức của FPT Long Châu',
              'Hotline tư vấn sức khỏe: 1800 6928',
            ],
            score: 10,
          ),
          const SizedBox(height: 12),

          // Image report
          _reportCard(
            icon: Icons.screenshot_monitor_rounded,
            title: 'Báo cáo hình ảnh',
            color: AppColors.secondary,
            analysis: 'Screenshot hiển thị giao diện chuyên nghiệp của Nhà Thuốc Long Châu với đầy đủ thông tin pháp lý.',
            evidence: [
              'Logo chính thức "Nhà Thuốc Long Châu" và "FPT Retail"',
              'Giao diện thiết kế chuyên nghiệp, nhất quán',
            ],
            score: 10,
          ),
          const SizedBox(height: 12),

          // Full report
          Container(
            padding: const EdgeInsets.all(16),
            decoration: UiTheme.cardDecoration,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.summarize_rounded, color: UiTheme.primary, size: 20),
                const SizedBox(width: 8),
                Text('Kết luận tổng hợp', style: AppTypography.labelLarge.copyWith(color: UiTheme.textPrimary)),
              ]),
              const SizedBox(height: 10),
              Text(
                'Website được xác định là nền tảng hợp pháp và đáng tin cậy của Nhà thuốc FPT Long Châu. Không có dấu hiệu lừa đảo hay vi phạm.',
                style: AppTypography.bodyMedium.copyWith(color: UiTheme.textSecondary, height: 1.5),
              ),
            ]),
          ),
          const SizedBox(height: 24),

          Row(children: [
            Expanded(child: OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.flag_outlined, size: 18),
              label: const Text('Báo cáo sai'),
              style: OutlinedButton.styleFrom(
                foregroundColor: UiTheme.warning, side: BorderSide(color: UiTheme.warning),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            )),
            const SizedBox(width: 12),
            Expanded(child: ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.search_rounded, size: 18),
              label: const Text('Phân tích tiếp'),
              style: UiTheme.primaryBtn.copyWith(
                minimumSize: WidgetStateProperty.all(const Size(0, 48)),
              ),
            )),
          ]),
        ]),
      ),
    );
  }

  Widget _scoreChip(String label, int score, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20),
      border: Border.all(color: color.withValues(alpha: 0.3)),
    ),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Text(label, style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary)),
      const SizedBox(width: 6),
      Text('$score/10', style: AppTypography.labelMedium.copyWith(color: color)),
    ]),
  );

  Widget _reportCard({
    required IconData icon, required String title, required Color color,
    required String analysis, required List<String> evidence, required int score,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: UiTheme.cardDecoration,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(title, style: AppTypography.labelLarge.copyWith(color: UiTheme.textPrimary))),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
            child: Text('$score/10', style: AppTypography.labelMedium.copyWith(color: color)),
          ),
        ]),
        const SizedBox(height: 10),
        Text(analysis, style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary, height: 1.5)),
        const SizedBox(height: 10),
        ...evidence.map((e) => Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(Icons.check_circle_rounded, color: UiTheme.success, size: 14),
            const SizedBox(width: 8),
            Expanded(child: Text(e, style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary))),
          ]),
        )),
      ]),
    );
  }
}
