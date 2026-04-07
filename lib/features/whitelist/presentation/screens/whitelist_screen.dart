import 'package:flutter/material.dart';
import '../../../../app/theme/typography.dart';
import '../../../ui_hub/ui_theme.dart';
import '../../../dashboard/mock/dashboard_mock.dart';

class WhitelistScreen extends StatefulWidget {
  const WhitelistScreen({super.key});
  @override
  State<WhitelistScreen> createState() => _WhitelistScreenState();
}

class _WhitelistScreenState extends State<WhitelistScreen> {
  late List<Map> _list;

  @override
  void initState() {
    super.initState();
    _list = List<Map>.from(DashboardMock.whitelist);
  }

  void _delete(int id) {
    setState(() => _list.removeWhere((e) => e['id'] == id));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: const Text('Đã xóa khỏi whitelist'),
      backgroundColor: UiTheme.success,
      behavior: SnackBarBehavior.floating,
    ));
  }

  void _showAddDialog() {
    final ctrl = TextEditingController();
    showDialog(context: context, builder: (_) => AlertDialog(
      backgroundColor: UiTheme.bgCard,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text('Thêm domain', style: AppTypography.h3.copyWith(color: UiTheme.textPrimary)),
      content: TextField(
        controller: ctrl,
        style: AppTypography.bodyMedium.copyWith(color: UiTheme.textPrimary),
        decoration: UiTheme.inputDecoration('example.com', prefix: Icons.link_rounded),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context),
          child: Text('Hủy', style: AppTypography.labelMedium.copyWith(color: UiTheme.textSecondary))),
        ElevatedButton(
          onPressed: () {
            if (ctrl.text.isNotEmpty) {
              setState(() => _list.add({
                'id': DateTime.now().millisecondsSinceEpoch,
                'domain_name': ctrl.text,
                'organization': '', 'source': 'manual', 'note': '',
              }));
            }
            Navigator.pop(context);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: UiTheme.primary, foregroundColor: Colors.white,
          ),
          child: const Text('Thêm'),
        ),
      ],
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: UiTheme.appBar(context, 'Danh sách trắng',
        actions: [
          IconButton(icon: Icon(Icons.add, color: UiTheme.primary), onPressed: _showAddDialog),
        ]),
      body: _list.isEmpty
        ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.playlist_add_check_rounded, color: UiTheme.textHint, size: 64),
            const SizedBox(height: 16),
            Text('Chưa có domain nào',
              style: AppTypography.h4.copyWith(color: UiTheme.textSecondary)),
            const SizedBox(height: 8),
            TextButton(onPressed: _showAddDialog,
              child: Text('Thêm domain đầu tiên',
                style: AppTypography.labelMedium.copyWith(color: UiTheme.primary))),
          ]))
        : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _list.length,
            itemBuilder: (_, i) {
              final item = _list[i];
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: UiTheme.cardDecoration,
                child: Row(children: [
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      color: UiTheme.success.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.check_circle_outline_rounded, color: UiTheme.success, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${item['domain_name']}',
                      style: AppTypography.labelLarge.copyWith(color: UiTheme.textPrimary)),
                    if ((item['organization'] as String).isNotEmpty)
                      Text('${item['organization']}',
                        style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary)),
                  ])),
                  IconButton(
                    icon: Icon(Icons.delete_outline_rounded, color: UiTheme.danger, size: 20),
                    onPressed: () => _delete(item['id'] as int),
                  ),
                ]),
              );
            },
          ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddDialog,
        backgroundColor: UiTheme.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: Text('Thêm domain', style: AppTypography.labelLarge.copyWith(color: Colors.white)),
      ),
    );
  }
}
