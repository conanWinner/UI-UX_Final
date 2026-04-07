import 'package:flutter/material.dart';
import '../../../../app/theme/typography.dart';
import '../../../ui_hub/ui_theme.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _notifications = [
    {'title': 'Phát hiện domain nguy hiểm', 'body': 'fabet.com đã bị phát hiện là trang cờ bạc', 'time': '2 phút trước', 'type': 'danger', 'read': false},
    {'title': 'Quét batch hoàn tất', 'body': '100 domain đã được quét. 12 vi phạm được phát hiện.', 'time': '1 giờ trước', 'type': 'info', 'read': false},
    {'title': 'Hạn mức sắp hết', 'body': 'Bạn còn 1 lượt AI Agent hôm nay', 'time': '3 giờ trước', 'type': 'warning', 'read': true},
    {'title': 'Cập nhật hệ thống', 'body': 'Model v2_multitask đã được cập nhật lên phiên bản mới', 'time': 'Hôm qua', 'type': 'success', 'read': true},
    {'title': 'Chào mừng đến ShieldNet', 'body': 'Tài khoản của bạn đã được kích hoạt thành công', 'time': '2 ngày trước', 'type': 'info', 'read': true},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: UiTheme.appBar(context, 'Thông báo',
        actions: [
          TextButton(
            onPressed: () => setState(() {
              for (final n in _notifications) { (n as Map<String, dynamic>)['read'] = true; }
            }),
            child: Text('Đọc tất cả', style: AppTypography.labelMedium.copyWith(color: UiTheme.primary)),
          ),
        ]),
      body: _notifications.isEmpty
        ? _buildEmpty()
        : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _notifications.length,
            itemBuilder: (_, i) => _notifCard(_notifications[i]),
          ),
    );
  }

  Widget _notifCard(Map n) {
    final type = n['type'] as String;
    final read = n['read'] as bool;
    final color = type == 'danger' ? UiTheme.danger
      : type == 'warning' ? UiTheme.warning
      : type == 'success' ? UiTheme.success
      : UiTheme.info;
    final icon = type == 'danger' ? Icons.warning_amber_rounded
      : type == 'warning' ? Icons.notifications_active_rounded
      : type == 'success' ? Icons.check_circle_rounded
      : Icons.info_rounded;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: read ? UiTheme.bgCard : color.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: read ? UiTheme.border : color.withValues(alpha: 0.2)),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 40, height: 40,
          decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text('${n['title']}', style: AppTypography.labelLarge.copyWith(
              color: UiTheme.textPrimary,
              fontWeight: read ? FontWeight.normal : FontWeight.bold,
            ))),
            if (!read) Container(width: 8, height: 8,
              decoration: BoxDecoration(color: UiTheme.primary, shape: BoxShape.circle)),
          ]),
          const SizedBox(height: 4),
          Text('${n['body']}', style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary, height: 1.4)),
          const SizedBox(height: 6),
          Text('${n['time']}', style: AppTypography.bodySmall.copyWith(color: UiTheme.textHint)),
        ])),
      ]),
    );
  }

  Widget _buildEmpty() => Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    Icon(Icons.notifications_none_rounded, color: UiTheme.textHint, size: 64),
    const SizedBox(height: 16),
    Text('Không có thông báo', style: AppTypography.h4.copyWith(color: UiTheme.textSecondary)),
  ]));
}
