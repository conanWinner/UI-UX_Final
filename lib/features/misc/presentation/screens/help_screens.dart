import 'package:flutter/material.dart';
import '../../../../app/theme/color_schemes.dart';
import '../../../../app/theme/typography.dart';
import '../../../ui_hub/ui_theme.dart';

// ── Help Center ───────────────────────────────────────────────────────────────
class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({super.key});

  static final _categories = [
    {'icon': Icons.search_rounded, 'title': 'Cách quét domain', 'count': 5},
    {'icon': Icons.psychology_rounded, 'title': 'AI Agent là gì?', 'count': 3},
    {'icon': Icons.workspace_premium_rounded, 'title': 'Gói Pro & thanh toán', 'count': 8},
    {'icon': Icons.shield_rounded, 'title': 'Bubble Protection', 'count': 6},
    {'icon': Icons.account_circle_rounded, 'title': 'Tài khoản & bảo mật', 'count': 4},
    {'icon': Icons.bug_report_rounded, 'title': 'Báo cáo lỗi', 'count': 2},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: UiTheme.appBar(context, 'Trung tâm hỗ trợ'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Search
          TextField(
            style: AppTypography.bodyMedium.copyWith(color: UiTheme.textPrimary),
            decoration: UiTheme.inputDecoration('Tìm kiếm câu hỏi...', prefix: Icons.search_rounded),
          ),
          const SizedBox(height: 24),
          Text('Chủ đề phổ biến', style: AppTypography.h4.copyWith(color: UiTheme.textPrimary)),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.6,
            ),
            itemCount: _categories.length,
            itemBuilder: (_, i) {
              final c = _categories[i];
              return GestureDetector(
                onTap: () {},
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: UiTheme.cardDecoration,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Icon(c['icon'] as IconData, color: UiTheme.primary, size: 24),
                    const SizedBox(height: 8),
                    Text('${c['title']}', style: AppTypography.labelMedium.copyWith(color: UiTheme.textPrimary)),
                    Text('${c['count']} bài viết',
                      style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary)),
                  ]),
                ),
              );
            },
          ),
          const SizedBox(height: 24),
          Text('Câu hỏi thường gặp', style: AppTypography.h4.copyWith(color: UiTheme.textPrimary)),
          const SizedBox(height: 12),
          ...[
            'Làm thế nào để quét domain?',
            'AI Agent khác gì quét thường?',
            'Tại sao kết quả bị sai?',
            'Cách hủy gói Pro?',
          ].map((q) => Container(
            margin: const EdgeInsets.only(bottom: 8),
            decoration: UiTheme.sectionDecoration,
            child: ListTile(
              title: Text(q, style: AppTypography.bodyMedium.copyWith(color: UiTheme.textPrimary)),
              trailing: Icon(Icons.arrow_forward_ios, color: UiTheme.textHint, size: 14),
              onTap: () {},
            ),
          )),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: UiTheme.primaryLight, borderRadius: BorderRadius.circular(12),
            ),
            child: Row(children: [
              const Icon(Icons.headset_mic_rounded, color: UiTheme.primary, size: 24),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Vẫn cần hỗ trợ?', style: AppTypography.labelLarge.copyWith(color: UiTheme.primary)),
                Text('Liên hệ đội ngũ hỗ trợ của chúng tôi',
                  style: AppTypography.bodySmall.copyWith(color: UiTheme.primary)),
              ])),
              Icon(Icons.arrow_forward_ios, color: UiTheme.primary, size: 14),
            ]),
          ),
        ]),
      ),
    );
  }
}

// ── Contact Support ───────────────────────────────────────────────────────────
class ContactSupportScreen extends StatefulWidget {
  const ContactSupportScreen({super.key});
  @override
  State<ContactSupportScreen> createState() => _ContactSupportScreenState();
}

class _ContactSupportScreenState extends State<ContactSupportScreen> {
  final _subjectCtrl = TextEditingController();
  final _msgCtrl = TextEditingController();
  bool _sent = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: UiTheme.appBar(context, 'Liên hệ hỗ trợ'),
      body: _sent ? _buildSuccess() : _buildForm(),
    );
  }

  Widget _buildForm() => SingleChildScrollView(
    padding: const EdgeInsets.all(20),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      // Contact options
      Row(children: [
        Expanded(child: _contactCard(Icons.email_outlined, 'Email', 'support@shieldnet.vn', UiTheme.primary)),
        const SizedBox(width: 12),
        Expanded(child: _contactCard(Icons.chat_bubble_outline_rounded, 'Live Chat', 'Phản hồi trong 2h', UiTheme.success)),
      ]),
      const SizedBox(height: 24),
      Text('Gửi yêu cầu hỗ trợ', style: AppTypography.h4.copyWith(color: UiTheme.textPrimary)),
      const SizedBox(height: 16),
      Text('Tiêu đề', style: AppTypography.labelMedium.copyWith(color: UiTheme.textSecondary)),
      const SizedBox(height: 8),
      TextField(
        controller: _subjectCtrl,
        style: AppTypography.bodyMedium.copyWith(color: UiTheme.textPrimary),
        decoration: UiTheme.inputDecoration('Mô tả ngắn vấn đề của bạn'),
      ),
      const SizedBox(height: 16),
      Text('Nội dung', style: AppTypography.labelMedium.copyWith(color: UiTheme.textSecondary)),
      const SizedBox(height: 8),
      TextField(
        controller: _msgCtrl, maxLines: 5,
        style: AppTypography.bodyMedium.copyWith(color: UiTheme.textPrimary),
        decoration: UiTheme.inputDecoration('Mô tả chi tiết vấn đề...'),
      ),
      const SizedBox(height: 24),
      SizedBox(
        width: double.infinity, height: 52,
        child: ElevatedButton(
          onPressed: () => setState(() => _sent = true),
          style: UiTheme.primaryBtn,
          child: const Text('Gửi yêu cầu'),
        ),
      ),
    ]),
  );

  Widget _contactCard(IconData icon, String title, String sub, Color color) => Container(
    padding: const EdgeInsets.all(14),
    decoration: UiTheme.cardDecoration,
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: color, size: 24),
      const SizedBox(height: 8),
      Text(title, style: AppTypography.labelLarge.copyWith(color: UiTheme.textPrimary)),
      Text(sub, style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary)),
    ]),
  );

  Widget _buildSuccess() => Center(child: Padding(
    padding: const EdgeInsets.all(32),
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(
        width: 88, height: 88,
        decoration: BoxDecoration(color: UiTheme.primaryLight, shape: BoxShape.circle),
        child: const Icon(Icons.check_circle_rounded, color: UiTheme.primary, size: 48),
      ),
      const SizedBox(height: 24),
      Text('Yêu cầu đã được gửi!', style: AppTypography.h2.copyWith(color: UiTheme.textPrimary)),
      const SizedBox(height: 12),
      Text('Chúng tôi sẽ phản hồi trong vòng 24 giờ.',
        style: AppTypography.bodyMedium.copyWith(color: UiTheme.textSecondary),
        textAlign: TextAlign.center),
      const SizedBox(height: 40),
      SizedBox(
        width: double.infinity, height: 52,
        child: ElevatedButton(
          onPressed: () => Navigator.pop(context),
          style: UiTheme.primaryBtn,
          child: const Text('Về trang chủ'),
        ),
      ),
    ]),
  ));
}

// ── What's New ────────────────────────────────────────────────────────────────
class WhatsNewScreen extends StatelessWidget {
  const WhatsNewScreen({super.key});

  static final _updates = [
    {'version': '1.2.0', 'date': '07/04/2026', 'items': [
      'Thêm AI Agent phân tích sâu website',
      'Cải thiện độ chính xác OCR tiếng Việt',
      'Thêm tính năng quét hàng loạt',
      'Giao diện mới, đồng bộ màu sắc',
    ]},
    {'version': '1.1.0', 'date': '01/03/2026', 'items': [
      'Bubble protection cải tiến',
      'Thêm lịch sử quét',
      'Hỗ trợ đa ngôn ngữ',
    ]},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: UiTheme.appBar(context, "What's New"),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _updates.length,
        itemBuilder: (_, i) {
          final u = _updates[i];
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: UiTheme.cardDecoration,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: i == 0 ? UiTheme.primaryLight : UiTheme.bg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: i == 0 ? UiTheme.primary : UiTheme.border),
                  ),
                  child: Text('v${u['version']}', style: AppTypography.labelMedium.copyWith(
                    color: i == 0 ? UiTheme.primary : UiTheme.textSecondary)),
                ),
                const SizedBox(width: 10),
                Text('${u['date']}', style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary)),
                if (i == 0) ...[
                  const SizedBox(width: 8),
                  UiTheme.badge('Mới nhất', UiTheme.success),
                ],
              ]),
              const SizedBox(height: 12),
              ...(u['items'] as List<String>).map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Icon(Icons.check_circle_rounded, color: UiTheme.success, size: 16),
                  const SizedBox(width: 8),
                  Expanded(child: Text(item, style: AppTypography.bodyMedium.copyWith(color: UiTheme.textPrimary))),
                ]),
              )),
            ]),
          );
        },
      ),
    );
  }
}

// ── Referral / Invite Friends ─────────────────────────────────────────────────
class ReferralScreen extends StatelessWidget {
  const ReferralScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: UiTheme.appBar(context, 'Mời bạn bè'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          Container(
            width: double.infinity, padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: AppGradients.gradientPrimaryLinear,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(children: [
              const Icon(Icons.people_rounded, color: Colors.white, size: 48),
              const SizedBox(height: 12),
              Text('Mời bạn bè, nhận thưởng!', style: AppTypography.h3.copyWith(color: Colors.white)),
              const SizedBox(height: 8),
              Text('Mỗi người bạn mời thành công, bạn nhận 7 ngày Pro miễn phí',
                style: AppTypography.bodySmall.copyWith(color: Colors.white70),
                textAlign: TextAlign.center),
            ]),
          ),
          const SizedBox(height: 24),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: UiTheme.cardDecoration,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Mã giới thiệu của bạn', style: AppTypography.labelMedium.copyWith(color: UiTheme.textSecondary)),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: UiTheme.primaryLight, borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text('SHIELD2026', style: AppTypography.h3.copyWith(
                    color: UiTheme.primary, letterSpacing: 3)),
                )),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: UiTheme.primary, foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Icon(Icons.copy_rounded, size: 20),
                ),
              ]),
            ]),
          ),
          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: UiTheme.cardDecoration,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Thống kê', style: AppTypography.labelLarge.copyWith(color: UiTheme.textPrimary)),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: _stat('3', 'Đã mời')),
                Expanded(child: _stat('2', 'Đã đăng ký')),
                Expanded(child: _stat('14 ngày', 'Đã nhận')),
              ]),
            ]),
          ),
          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity, height: 52,
            child: ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.share_rounded, size: 20),
              label: const Text('Chia sẻ ngay'),
              style: UiTheme.primaryBtn,
            ),
          ),
        ]),
      ),
    );
  }

  Widget _stat(String value, String label) => Column(children: [
    Text(value, style: AppTypography.h3.copyWith(color: UiTheme.primary)),
    Text(label, style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary)),
  ]);
}
