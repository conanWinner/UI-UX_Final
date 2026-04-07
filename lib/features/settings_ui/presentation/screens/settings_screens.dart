import 'package:flutter/material.dart';
import '../../../../app/theme/color_schemes.dart';
import '../../../../app/theme/typography.dart';
import '../../../ui_hub/ui_theme.dart';

// ── Language Settings ─────────────────────────────────────────────────────────
class LanguageSettingsScreen extends StatefulWidget {
  const LanguageSettingsScreen({super.key});
  @override
  State<LanguageSettingsScreen> createState() => _LanguageSettingsScreenState();
}

class _LanguageSettingsScreenState extends State<LanguageSettingsScreen> {
  String _lang = 'vi';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: UiTheme.appBar(context, 'Ngôn ngữ'),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Container(
          decoration: UiTheme.cardDecoration,
          child: Column(children: [
            _langItem('vi', '🇻🇳', 'Tiếng Việt'),
            Divider(height: 1, color: UiTheme.border),
            _langItem('en', '🇺🇸', 'English'),
          ]),
        ),
      ),
    );
  }

  Widget _langItem(String code, String flag, String name) => InkWell(
    onTap: () => setState(() => _lang = code),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(children: [
        Text(flag, style: const TextStyle(fontSize: 24)),
        const SizedBox(width: 14),
        Expanded(child: Text(name, style: AppTypography.bodyMedium.copyWith(color: UiTheme.textPrimary))),
        if (_lang == code) Icon(Icons.check_circle_rounded, color: UiTheme.primary, size: 20),
      ]),
    ),
  );
}

// ── Notification Settings ─────────────────────────────────────────────────────
class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});
  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  bool _scanAlert = true;
  bool _quotaAlert = true;
  bool _systemUpdate = false;
  bool _promo = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: UiTheme.appBar(context, 'Thông báo'),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          _section('Bảo mật', [
            _toggle('Cảnh báo domain nguy hiểm', 'Khi phát hiện mối đe dọa', _scanAlert,
              (v) => setState(() => _scanAlert = v)),
            _toggle('Hạn mức sắp hết', 'Khi còn 10% quota', _quotaAlert,
              (v) => setState(() => _quotaAlert = v)),
          ]),
          const SizedBox(height: 12),
          _section('Hệ thống', [
            _toggle('Cập nhật hệ thống', 'Thông báo phiên bản mới', _systemUpdate,
              (v) => setState(() => _systemUpdate = v)),
            _toggle('Khuyến mãi', 'Ưu đãi và tin tức', _promo,
              (v) => setState(() => _promo = v)),
          ]),
        ]),
      ),
    );
  }

  Widget _section(String title, List<Widget> items) => Column(
    crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: const EdgeInsets.only(left: 4, bottom: 8),
        child: Text(title, style: AppTypography.labelSmall.copyWith(color: UiTheme.textSecondary))),
      Container(decoration: UiTheme.cardDecoration, child: Column(children: items)),
    ]);

  Widget _toggle(String label, String sub, bool value, ValueChanged<bool> onChanged) =>
    Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: AppTypography.bodyMedium.copyWith(color: UiTheme.textPrimary)),
          Text(sub, style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary)),
        ])),
        Switch(value: value, onChanged: onChanged, activeColor: UiTheme.primary),
      ]),
    );
}

// ── Privacy Settings ──────────────────────────────────────────────────────────
class PrivacySettingsScreen extends StatefulWidget {
  const PrivacySettingsScreen({super.key});
  @override
  State<PrivacySettingsScreen> createState() => _PrivacySettingsScreenState();
}

class _PrivacySettingsScreenState extends State<PrivacySettingsScreen> {
  bool _analytics = true;
  bool _crashReport = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: UiTheme.appBar(context, 'Quyền riêng tư'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            decoration: UiTheme.cardDecoration,
            child: Column(children: [
              _toggle('Phân tích sử dụng', 'Giúp cải thiện ứng dụng', _analytics,
                (v) => setState(() => _analytics = v)),
              Divider(height: 1, color: UiTheme.border),
              _toggle('Báo cáo lỗi', 'Gửi báo cáo crash tự động', _crashReport,
                (v) => setState(() => _crashReport = v)),
            ]),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: UiTheme.cardDecoration,
            child: Column(children: [
              _menuItem(Icons.delete_outline_rounded, 'Xóa dữ liệu cá nhân', UiTheme.danger, () {}),
              Divider(height: 1, color: UiTheme.border),
              _menuItem(Icons.download_rounded, 'Tải xuống dữ liệu của tôi', UiTheme.primary, () {}),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _toggle(String label, String sub, bool value, ValueChanged<bool> onChanged) =>
    Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: AppTypography.bodyMedium.copyWith(color: UiTheme.textPrimary)),
          Text(sub, style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary)),
        ])),
        Switch(value: value, onChanged: onChanged, activeColor: UiTheme.primary),
      ]),
    );

  Widget _menuItem(IconData icon, String label, Color color, VoidCallback onTap) =>
    InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 14),
          Expanded(child: Text(label, style: AppTypography.bodyMedium.copyWith(color: color))),
          Icon(Icons.arrow_forward_ios, color: UiTheme.textHint, size: 14),
        ]),
      ),
    );
}

// ── About App ─────────────────────────────────────────────────────────────────
class AboutAppScreen extends StatelessWidget {
  const AboutAppScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: UiTheme.appBar(context, 'Về ShieldNet'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          Container(
            width: 80, height: 80,
            decoration: BoxDecoration(color: UiTheme.primaryLight, borderRadius: BorderRadius.circular(20)),
            child: const Icon(Icons.shield_rounded, color: UiTheme.primary, size: 44),
          ),
          const SizedBox(height: 16),
          Text('ShieldNet', style: AppTypography.h2.copyWith(color: UiTheme.textPrimary)),
          Text('Phiên bản 1.2.0 (Build 3)',
            style: AppTypography.bodyMedium.copyWith(color: UiTheme.textSecondary)),
          const SizedBox(height: 8),
          UiTheme.badge('Cập nhật mới nhất', UiTheme.success),
          const SizedBox(height: 28),

          Container(
            decoration: UiTheme.cardDecoration,
            child: Column(children: [
              _infoRow('Phiên bản', '1.2.0'),
              Divider(height: 1, color: UiTheme.border),
              _infoRow('Build', '3'),
              Divider(height: 1, color: UiTheme.border),
              _infoRow('Cập nhật', '07/04/2026'),
              Divider(height: 1, color: UiTheme.border),
              _infoRow('Nhà phát triển', 'VKU ShieldNet Team'),
            ]),
          ),
          const SizedBox(height: 16),

          Container(
            decoration: UiTheme.cardDecoration,
            child: Column(children: [
              _linkItem(Icons.description_outlined, 'Điều khoản sử dụng'),
              Divider(height: 1, color: UiTheme.border),
              _linkItem(Icons.privacy_tip_outlined, 'Chính sách bảo mật'),
              Divider(height: 1, color: UiTheme.border),
              _linkItem(Icons.code_rounded, 'Giấy phép mã nguồn mở'),
            ]),
          ),
          const SizedBox(height: 24),
          Text('© 2026 ShieldNet. All rights reserved.',
            style: AppTypography.bodySmall.copyWith(color: UiTheme.textHint)),
        ]),
      ),
    );
  }

  Widget _infoRow(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: AppTypography.bodyMedium.copyWith(color: UiTheme.textSecondary)),
      Text(value, style: AppTypography.bodyMedium.copyWith(color: UiTheme.textPrimary)),
    ]),
  );

  Widget _linkItem(IconData icon, String label) => InkWell(
    onTap: () {},
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(children: [
        Icon(icon, color: UiTheme.textSecondary, size: 20),
        const SizedBox(width: 14),
        Expanded(child: Text(label, style: AppTypography.bodyMedium.copyWith(color: UiTheme.textPrimary))),
        Icon(Icons.arrow_forward_ios, color: UiTheme.textHint, size: 14),
      ]),
    ),
  );
}

// ── Terms & Privacy ───────────────────────────────────────────────────────────
class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) => _TextContentScreen(
    title: 'Điều khoản sử dụng',
    content: '''**1. Chấp nhận điều khoản**
Bằng cách sử dụng ShieldNet, bạn đồng ý với các điều khoản này.

**2. Mô tả dịch vụ**
ShieldNet cung cấp dịch vụ kiểm tra an toàn domain và URL, phát hiện nội dung lừa đảo và bảo vệ người dùng khỏi các mối đe dọa trực tuyến.

**3. Tài khoản người dùng**
Bạn chịu trách nhiệm bảo mật thông tin đăng nhập. Không chia sẻ tài khoản với người khác.

**4. Giới hạn sử dụng**
Gói Free: 20 lượt/ngày. Gói Pro: 100 lượt/ngày. Không được sử dụng để spam hoặc tấn công hệ thống.

**5. Thanh toán**
Gói Pro được tính phí theo tháng hoặc năm. Không hoàn tiền sau khi thanh toán.

**6. Chấm dứt dịch vụ**
Chúng tôi có quyền chấm dứt tài khoản vi phạm điều khoản.''',
  );
}

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) => _TextContentScreen(
    title: 'Chính sách bảo mật',
    content: '''**1. Thông tin thu thập**
Chúng tôi thu thập: email, tên đăng nhập, lịch sử quét domain (ẩn danh).

**2. Sử dụng thông tin**
Thông tin được dùng để cung cấp dịch vụ, cải thiện model AI và gửi thông báo quan trọng.

**3. Bảo mật dữ liệu**
Tất cả dữ liệu được mã hóa TLS/SSL. Không bán dữ liệu cho bên thứ ba.

**4. Cookie**
Chúng tôi sử dụng cookie để duy trì phiên đăng nhập.

**5. Quyền của bạn**
Bạn có quyền xem, sửa, xóa dữ liệu cá nhân bất cứ lúc nào.

**6. Liên hệ**
Email: privacy@shieldnet.vn''',
  );
}

class _TextContentScreen extends StatelessWidget {
  final String title;
  final String content;
  const _TextContentScreen({required this.title, required this.content});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: UiTheme.appBar(context, title),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: UiTheme.cardDecoration,
          child: Text(content, style: AppTypography.bodyMedium.copyWith(
            color: UiTheme.textPrimary, height: 1.7)),
        ),
      ),
    );
  }
}
