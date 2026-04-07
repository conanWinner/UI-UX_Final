import 'package:flutter/material.dart';
import '../../../../app/theme/typography.dart';
import '../../../ui_hub/ui_theme.dart';

class KeywordsScreen extends StatefulWidget {
  const KeywordsScreen({super.key});
  @override
  State<KeywordsScreen> createState() => _KeywordsScreenState();
}

class _KeywordsScreenState extends State<KeywordsScreen> {
  String _selectedType = 'Tất cả';
  final _searchCtrl = TextEditingController();

  final _types = ['Tất cả', 'Cờ bạc', 'Y tế', 'Ngân hàng', 'Báo chí', 'Giáo dục'];

  final _keywords = [
    {'keyword': 'cá cược', 'type': 'Cờ bạc', 'violation_level': 2},
    {'keyword': 'casino', 'type': 'Cờ bạc', 'violation_level': 2},
    {'keyword': 'thực phẩm chức năng', 'type': 'Y tế', 'violation_level': 0},
    {'keyword': 'vay tiền', 'type': 'Ngân hàng', 'violation_level': 1},
    {'keyword': 'tín dụng đen', 'type': 'Ngân hàng', 'violation_level': 2},
    {'keyword': 'báo chí', 'type': 'Báo chí', 'violation_level': 0},
    {'keyword': 'học bổng', 'type': 'Giáo dục', 'violation_level': 0},
  ];

  List get _filtered {
    var list = _keywords;
    if (_selectedType != 'Tất cả') list = list.where((k) => k['type'] == _selectedType).toList();
    if (_searchCtrl.text.isNotEmpty) {
      list = list.where((k) => (k['keyword'] as String).contains(_searchCtrl.text)).toList();
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: UiTheme.appBar(context, 'Từ khóa',
        actions: [IconButton(icon: Icon(Icons.add, color: UiTheme.primary), onPressed: () {})]),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            TextField(
              controller: _searchCtrl,
              onChanged: (_) => setState(() {}),
              style: AppTypography.bodyMedium.copyWith(color: UiTheme.textPrimary),
              decoration: UiTheme.inputDecoration('Tìm từ khóa...', prefix: Icons.search_rounded),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _types.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final active = _selectedType == _types[i];
                  return GestureDetector(
                    onTap: () => setState(() => _selectedType = _types[i]),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: active ? UiTheme.primary : UiTheme.bgCard,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: active ? UiTheme.primary : UiTheme.border),
                      ),
                      child: Text(_types[i], style: AppTypography.labelMedium.copyWith(
                        color: active ? Colors.white : UiTheme.textSecondary,
                      )),
                    ),
                  );
                },
              ),
            ),
          ]),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _filtered.length,
            itemBuilder: (_, i) {
              final kw = _filtered[i];
              final level = kw['violation_level'] as int;
              final color = level == 0 ? UiTheme.success : (level == 1 ? UiTheme.warning : UiTheme.danger);
              final levelLabel = level == 0 ? 'Thấp' : (level == 1 ? 'Trung bình' : 'Cao');
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(14),
                decoration: UiTheme.sectionDecoration,
                child: Row(children: [
                  Container(width: 8, height: 8,
                    decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${kw['keyword']}',
                      style: AppTypography.labelLarge.copyWith(color: UiTheme.textPrimary)),
                    Text('${kw['type']}',
                      style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary)),
                  ])),
                  UiTheme.badge('Vi phạm: $levelLabel', color),
                ]),
              );
            },
          ),
        ),
      ]),
    );
  }
}
