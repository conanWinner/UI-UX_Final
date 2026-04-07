import 'package:flutter/material.dart';
import '../../../../app/theme/typography.dart';
import '../../../ui_hub/ui_theme.dart';

// ── Whitelist Detail ──────────────────────────────────────────────────────────
class WhitelistDetailScreen extends StatelessWidget {
  const WhitelistDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: UiTheme.appBar(context, 'Chi tiết whitelist',
        actions: [IconButton(icon: Icon(Icons.delete_outline_rounded, color: UiTheme.danger), onPressed: () {})]),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: UiTheme.cardDecoration,
            child: Row(children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(color: UiTheme.success.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                child: Icon(Icons.check_circle_rounded, color: UiTheme.success, size: 26),
              ),
              const SizedBox(width: 14),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('google.com', style: AppTypography.h3.copyWith(color: UiTheme.textPrimary)),
                UiTheme.badge('Đã tin tưởng', UiTheme.success),
              ]),
            ]),
          ),
          const SizedBox(height: 16),

          Container(
            decoration: UiTheme.cardDecoration,
            child: Column(children: [
              _row('Tổ chức', 'Google LLC'),
              _div(),
              _row('Nguồn', 'Thêm thủ công'),
              _div(),
              _row('Ghi chú', 'Trusted search engine'),
              _div(),
              _row('Ngày thêm', '01/04/2026'),
              _div(),
              _row('Thêm bởi', 'demo'),
            ]),
          ),
          const SizedBox(height: 24),

          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: UiTheme.primaryLight, borderRadius: BorderRadius.circular(12),
            ),
            child: Row(children: [
              const Icon(Icons.info_outline, color: UiTheme.primary, size: 18),
              const SizedBox(width: 10),
              Expanded(child: Text(
                'Domain này sẽ không bị cảnh báo khi quét.',
                style: AppTypography.bodySmall.copyWith(color: UiTheme.primary),
              )),
            ]),
          ),
          const Spacer(),

          SizedBox(
            width: double.infinity, height: 52,
            child: OutlinedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.delete_outline_rounded, size: 18),
              label: const Text('Xóa khỏi whitelist'),
              style: OutlinedButton.styleFrom(
                foregroundColor: UiTheme.danger, side: BorderSide(color: UiTheme.danger),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _row(String l, String v) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(l, style: AppTypography.bodyMedium.copyWith(color: UiTheme.textSecondary)),
      Text(v, style: AppTypography.bodyMedium.copyWith(color: UiTheme.textPrimary)),
    ]));
  Widget _div() => Divider(height: 1, color: UiTheme.border, indent: 16, endIndent: 16);
}

// ── Domain Types List ─────────────────────────────────────────────────────────
class DomainTypesScreen extends StatelessWidget {
  const DomainTypesScreen({super.key});

  static final _types = [
    {'id': -1, 'name': 'Không hoạt động', 'desc': 'Tên miền không hoạt động', 'color': 0xFF9E9E9E},
    {'id': 0, 'name': 'Báo chí, tin tức', 'desc': 'Trang báo, tạp chí điện tử', 'color': 0xFF2A88F4},
    {'id': 1, 'name': 'Nội dung 18+', 'desc': 'Nội dung nhạy cảm, người lớn', 'color': 0xFFE14747},
    {'id': 2, 'name': 'Cờ bạc, cá cược', 'desc': 'Cá cược thể thao, xổ số', 'color': 0xFFE14747},
    {'id': 3, 'name': 'Vay tín dụng', 'desc': 'Cho vay tiền mặt, tín dụng', 'color': 0xFFFF8403},
    {'id': 4, 'name': 'Đầu tư tài chính', 'desc': 'Tiền mã hóa, đầu tư', 'color': 0xFFF9BB00},
    {'id': 5, 'name': 'Nhà nước, giáo dục', 'desc': 'Cơ quan nhà nước, trường học', 'color': 0xFF40C58B},
    {'id': 6, 'name': 'Thương mại điện tử', 'desc': 'Cửa hàng online', 'color': 0xFF00BFA5},
    {'id': 7, 'name': 'Mạng xã hội', 'desc': 'Diễn đàn, blog cá nhân', 'color': 0xFF8B5CF6},
    {'id': 8, 'name': 'Game, giải trí', 'desc': 'Game online, mua bán tài khoản', 'color': 0xFFFF8403},
    {'id': 9, 'name': 'Chưa xác định', 'desc': 'Không thuộc loại nào', 'color': 0xFF9E9E9E},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: UiTheme.appBar(context, 'Phân loại domain'),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _types.length,
        itemBuilder: (_, i) {
          final t = _types[i];
          final color = Color(t['color'] as int);
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(14),
            decoration: UiTheme.sectionDecoration,
            child: Row(children: [
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8),
                ),
                child: Center(child: Text('${t['id']}',
                  style: AppTypography.labelMedium.copyWith(color: color))),
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${t['name']}', style: AppTypography.labelLarge.copyWith(color: UiTheme.textPrimary)),
                Text('${t['desc']}', style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary)),
              ])),
              Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
            ]),
          );
        },
      ),
    );
  }
}

// ── Notification Detail ───────────────────────────────────────────────────────
class NotificationDetailScreen extends StatelessWidget {
  const NotificationDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: UiTheme.appBar(context, 'Chi tiết thông báo'),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: UiTheme.cardDecoration,
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(
                  color: UiTheme.danger.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.warning_amber_rounded, color: UiTheme.danger, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Phát hiện domain nguy hiểm',
                  style: AppTypography.labelLarge.copyWith(color: UiTheme.textPrimary)),
                const SizedBox(height: 4),
                Text('10:30 - 07/04/2026',
                  style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary)),
              ])),
            ]),
          ),
          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: UiTheme.cardDecoration,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Nội dung', style: AppTypography.labelLarge.copyWith(color: UiTheme.textPrimary)),
              const SizedBox(height: 10),
              Text(
                'ShieldNet đã phát hiện domain fabet.com là trang cờ bạc trực tuyến. Domain này đã được ghi nhận vào lịch sử vi phạm của bạn.',
                style: AppTypography.bodyMedium.copyWith(color: UiTheme.textSecondary, height: 1.6),
              ),
            ]),
          ),
          const SizedBox(height: 16),

          Container(
            decoration: UiTheme.cardDecoration,
            child: Column(children: [
              _row('Domain', 'fabet.com'),
              _div(),
              _row('Phân loại', 'Cờ bạc'),
              _div(),
              _row('Mức độ', '⚠️ Vi phạm'),
            ]),
          ),
          const Spacer(),

          SizedBox(
            width: double.infinity, height: 52,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: UiTheme.primaryBtn,
              child: const Text('Xem chi tiết kết quả'),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _row(String l, String v) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(l, style: AppTypography.bodyMedium.copyWith(color: UiTheme.textSecondary)),
      Text(v, style: AppTypography.bodyMedium.copyWith(color: UiTheme.textPrimary)),
    ]));
  Widget _div() => Divider(height: 1, color: UiTheme.border, indent: 16, endIndent: 16);
}

// ── Dashboard Empty State ─────────────────────────────────────────────────────
class DashboardEmptyScreen extends StatelessWidget {
  const DashboardEmptyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: UiTheme.appBar(context, 'Dashboard'),
      body: Center(child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.dashboard_outlined, color: UiTheme.textHint, size: 72),
          const SizedBox(height: 20),
          Text('Chưa có dữ liệu', style: AppTypography.h3.copyWith(color: UiTheme.textPrimary)),
          const SizedBox(height: 8),
          Text('Bắt đầu quét domain để xem thống kê tại đây.',
            style: AppTypography.bodyMedium.copyWith(color: UiTheme.textSecondary),
            textAlign: TextAlign.center),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity, height: 52,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.search_rounded, size: 20),
              label: const Text('Quét domain đầu tiên'),
              style: UiTheme.primaryBtn,
            ),
          ),
        ]),
      )),
    );
  }
}
