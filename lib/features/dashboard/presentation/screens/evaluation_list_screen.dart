import 'package:flutter/material.dart';
import '../../../../app/theme/typography.dart';
import '../../../ui_hub/ui_theme.dart';
import '../../mock/dashboard_mock.dart';
import 'evaluation_detail_screen.dart';

class EvaluationListScreen extends StatefulWidget {
  const EvaluationListScreen({super.key});

  @override
  State<EvaluationListScreen> createState() => _EvaluationListScreenState();
}

class _EvaluationListScreenState extends State<EvaluationListScreen> {
  String _filter = 'all';
  final _searchCtrl = TextEditingController();

  List get _filtered {
    var list = DashboardMock.evaluations;
    if (_filter == 'safe') list = list.where((e) => e['result'] == 0).toList();
    if (_filter == 'violation') list = list.where((e) => e['result'] != 0).toList();
    if (_searchCtrl.text.isNotEmpty) {
      list = list.where((e) =>
        (e['domain_name'] as String).contains(_searchCtrl.text)).toList();
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: UiTheme.appBar(context, 'Danh sách đánh giá'),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            TextField(
              controller: _searchCtrl,
              onChanged: (_) => setState(() {}),
              style: AppTypography.bodyMedium.copyWith(color: UiTheme.textPrimary),
              decoration: UiTheme.inputDecoration('Tìm kiếm domain...', prefix: Icons.search_rounded),
            ),
            const SizedBox(height: 12),
            Row(children: [
              _chip('Tất cả', 'all'),
              const SizedBox(width: 8),
              _chip('An toàn', 'safe'),
              const SizedBox(width: 8),
              _chip('Vi phạm', 'violation'),
            ]),
          ]),
        ),
        Expanded(
          child: _filtered.isEmpty
            ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.search_off_rounded, color: UiTheme.textHint, size: 56),
                const SizedBox(height: 12),
                Text('Không tìm thấy kết quả',
                  style: AppTypography.bodyMedium.copyWith(color: UiTheme.textSecondary)),
              ]))
            : ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _filtered.length,
                itemBuilder: (_, i) => _evalCard(_filtered[i]),
              ),
        ),
      ]),
    );
  }

  Widget _chip(String label, String value) {
    final active = _filter == value;
    return GestureDetector(
      onTap: () => setState(() => _filter = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: active ? UiTheme.primary : UiTheme.bgCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: active ? UiTheme.primary : UiTheme.border),
        ),
        child: Text(label, style: AppTypography.labelMedium.copyWith(
          color: active ? Colors.white : UiTheme.textSecondary,
        )),
      ),
    );
  }

  Widget _evalCard(Map eval) {
    final isSafe = eval['result'] == 0;
    final isWarning = eval['result'] == 21;
    final color = isSafe ? UiTheme.success : (isWarning ? UiTheme.warning : UiTheme.danger);
    final label = isSafe ? 'An toàn' : (isWarning ? 'Cảnh báo' : 'Vi phạm');

    return GestureDetector(
      onTap: () => Navigator.push(context,
        MaterialPageRoute(builder: (_) => const EvaluationDetailScreen())),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: UiTheme.cardDecoration,
        child: Row(children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(isSafe ? Icons.check_circle_rounded : Icons.warning_amber_rounded,
              color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${eval['domain_name']}',
              style: AppTypography.labelLarge.copyWith(color: UiTheme.textPrimary)),
            const SizedBox(height: 2),
            Text('${eval['type_name']}',
              style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary)),
          ])),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            UiTheme.badge(label, color),
            const SizedBox(height: 4),
            Icon(Icons.arrow_forward_ios, color: UiTheme.textHint, size: 12),
          ]),
        ]),
      ),
    );
  }
}
