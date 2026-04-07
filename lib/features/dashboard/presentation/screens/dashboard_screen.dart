import 'package:flutter/material.dart';
import '../../../../app/theme/color_schemes.dart';
import '../../../../app/theme/typography.dart';
import '../../../ui_hub/ui_theme.dart';
import '../../mock/dashboard_mock.dart';
import 'evaluation_list_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final stats = DashboardMock.stats;
    final quota = DashboardMock.quota;

    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: AppBar(
        backgroundColor: UiTheme.bgCard,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: Text('Dashboard', style: AppTypography.h3.copyWith(color: UiTheme.textPrimary)),
        actions: [
          IconButton(icon: Icon(Icons.notifications_outlined, color: UiTheme.textSecondary), onPressed: () {}),
        ],
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: UiTheme.border)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Period selector
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: UiTheme.bgCard, borderRadius: BorderRadius.circular(8),
              border: Border.all(color: UiTheme.border),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.calendar_today, color: UiTheme.textSecondary, size: 16),
              const SizedBox(width: 8),
              Text('${stats['period_days']} ngày gần nhất',
                style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary)),
              Icon(Icons.arrow_drop_down, color: UiTheme.textSecondary),
            ]),
          ),
          const SizedBox(height: 20),

          // Stats grid
          Row(children: [
            Expanded(child: _statCard('Tổng quét', '${stats['total_evaluated']}',
              Icons.search_rounded, UiTheme.primary)),
            const SizedBox(width: 12),
            Expanded(child: _statCard('Vi phạm', '${stats['total_violations']}',
              Icons.warning_amber_rounded, UiTheme.danger)),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _statCard('Tỷ lệ vi phạm', '${stats['violation_ratio']}',
              Icons.pie_chart_rounded, AppColors.attention)),
            const SizedBox(width: 12),
            Expanded(child: _statCard('An toàn',
              '${(stats['total_evaluated'] as int) - (stats['total_violations'] as int)}',
              Icons.check_circle_rounded, UiTheme.success)),
          ]),
          const SizedBox(height: 24),

          // Quota
          Text('Hạn mức hôm nay', style: AppTypography.h4.copyWith(color: UiTheme.textPrimary)),
          const SizedBox(height: 12),
          _quotaCard('Đánh giá thường', quota['normal'] as Map, UiTheme.primary),
          const SizedBox(height: 8),
          _quotaCard('AI Agent', quota['agent'] as Map, AppColors.secondary),
          const SizedBox(height: 24),

          // By type
          Text('Phân loại vi phạm', style: AppTypography.h4.copyWith(color: UiTheme.textPrimary)),
          const SizedBox(height: 12),
          ...(stats['by_type'] as List).map((t) => _typeRow(t as Map)),
          const SizedBox(height: 24),

          // Recent
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('Đánh giá gần đây', style: AppTypography.h4.copyWith(color: UiTheme.textPrimary)),
            TextButton(
              onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const EvaluationListScreen())),
              child: Text('Xem tất cả', style: AppTypography.labelMedium.copyWith(color: UiTheme.primary)),
            ),
          ]),
          const SizedBox(height: 8),
          ...DashboardMock.evaluations.take(3).map((e) => _evalItem(e)),
        ]),
      ),
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: UiTheme.cardDecoration,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(height: 12),
        Text(value, style: AppTypography.h2.copyWith(color: UiTheme.textPrimary)),
        const SizedBox(height: 2),
        Text(label, style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary)),
      ]),
    );
  }

  Widget _quotaCard(String label, Map quota, Color color) {
    final used = quota['used'] as int;
    final limit = quota['limit'] as int;
    final remaining = quota['remaining'] as int;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: UiTheme.cardDecoration,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(label, style: AppTypography.labelLarge.copyWith(color: UiTheme.textPrimary)),
          Text('$remaining còn lại', style: AppTypography.labelMedium.copyWith(color: color)),
        ]),
        const SizedBox(height: 10),
        ClipRRect(borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(value: used / limit, minHeight: 6,
            backgroundColor: UiTheme.border,
            valueColor: AlwaysStoppedAnimation(color))),
        const SizedBox(height: 6),
        Text('$used / $limit đã dùng',
          style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary)),
      ]),
    );
  }

  Widget _typeRow(Map type) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: UiTheme.sectionDecoration,
      child: Row(children: [
        Container(width: 8, height: 8,
          decoration: BoxDecoration(color: UiTheme.danger, shape: BoxShape.circle)),
        const SizedBox(width: 12),
        Expanded(child: Text('${type['type__name']}',
          style: AppTypography.bodyMedium.copyWith(color: UiTheme.textPrimary))),
        Text('${type['count']} domain',
          style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary)),
      ]),
    );
  }

  Widget _evalItem(Map eval) {
    final isSafe = eval['result'] == 0;
    final color = isSafe ? UiTheme.success : UiTheme.danger;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: UiTheme.sectionDecoration,
      child: Row(children: [
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(isSafe ? Icons.check_circle_rounded : Icons.warning_amber_rounded,
            color: color, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${eval['domain_name']}',
            style: AppTypography.labelLarge.copyWith(color: UiTheme.textPrimary)),
          Text('${eval['type_name']}',
            style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary)),
        ])),
        UiTheme.badge(isSafe ? 'An toàn' : 'Vi phạm', color),
      ]),
    );
  }
}
