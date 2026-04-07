import 'package:flutter/material.dart';
import '../../../../app/theme/typography.dart';
import '../../../ui_hub/ui_theme.dart';

// ── No Internet ──────────────────────────────────────────────────────────────
class NoInternetScreen extends StatelessWidget {
  const NoInternetScreen({super.key});

  @override
  Widget build(BuildContext context) => _ErrorBase(
    icon: Icons.wifi_off_rounded,
    color: UiTheme.textSecondary,
    title: 'Không có kết nối',
    message: 'Vui lòng kiểm tra kết nối internet và thử lại.',
    actionLabel: 'Thử lại',
    onAction: () => Navigator.pop(context),
  );
}

// ── Server Error ─────────────────────────────────────────────────────────────
class ServerErrorScreen extends StatelessWidget {
  const ServerErrorScreen({super.key});

  @override
  Widget build(BuildContext context) => _ErrorBase(
    icon: Icons.cloud_off_rounded,
    color: UiTheme.danger,
    title: 'Lỗi máy chủ (500)',
    message: 'Máy chủ đang gặp sự cố. Vui lòng thử lại sau ít phút.',
    actionLabel: 'Thử lại',
    onAction: () => Navigator.pop(context),
  );
}

// ── Session Expired ───────────────────────────────────────────────────────────
class SessionExpiredScreen extends StatelessWidget {
  const SessionExpiredScreen({super.key});

  @override
  Widget build(BuildContext context) => _ErrorBase(
    icon: Icons.lock_clock_rounded,
    color: UiTheme.warning,
    title: 'Phiên đăng nhập hết hạn',
    message: 'Phiên làm việc của bạn đã hết hạn. Vui lòng đăng nhập lại.',
    actionLabel: 'Đăng nhập lại',
    onAction: () => Navigator.pushReplacementNamed(context, '/login'),
  );
}

// ── Rate Limit ────────────────────────────────────────────────────────────────
class RateLimitScreen extends StatelessWidget {
  const RateLimitScreen({super.key});

  @override
  Widget build(BuildContext context) => _ErrorBase(
    icon: Icons.hourglass_empty_rounded,
    color: UiTheme.warning,
    title: 'Đã hết hạn mức',
    message: 'Bạn đã sử dụng hết hạn mức hôm nay. Hạn mức sẽ được reset sau 1 giờ.',
    actionLabel: 'Xem hạn mức',
    onAction: () => Navigator.pop(context),
    extra: Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: UiTheme.warning.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: UiTheme.warning.withValues(alpha: 0.3)),
      ),
      child: Row(children: [
        Icon(Icons.timer_outlined, color: UiTheme.warning, size: 18),
        const SizedBox(width: 8),
        Text('Reset sau: 1h 0m', style: AppTypography.bodyMedium.copyWith(color: UiTheme.warning)),
      ]),
    ),
  );
}

// ── Not Found ─────────────────────────────────────────────────────────────────
class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) => _ErrorBase(
    icon: Icons.search_off_rounded,
    color: UiTheme.textSecondary,
    title: 'Không tìm thấy (404)',
    message: 'Trang bạn đang tìm kiếm không tồn tại hoặc đã bị xóa.',
    actionLabel: 'Về trang chủ',
    onAction: () => Navigator.pushReplacementNamed(context, '/home'),
  );
}

// ── Maintenance ───────────────────────────────────────────────────────────────
class MaintenanceScreen extends StatelessWidget {
  const MaintenanceScreen({super.key});

  @override
  Widget build(BuildContext context) => _ErrorBase(
    icon: Icons.construction_rounded,
    color: UiTheme.info,
    title: 'Đang bảo trì',
    message: 'Hệ thống đang được nâng cấp. Vui lòng quay lại sau.',
    actionLabel: 'Làm mới',
    onAction: () => Navigator.pop(context),
  );
}

// ── Shared base widget ────────────────────────────────────────────────────────
class _ErrorBase extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;
  final Widget? extra;

  const _ErrorBase({
    required this.icon, required this.color, required this.title,
    required this.message, required this.actionLabel, required this.onAction,
    this.extra,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: AppBar(
        backgroundColor: UiTheme.bgCard, elevation: 0, surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: UiTheme.textSecondary, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: UiTheme.border)),
      ),
      body: Center(child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(
            width: 88, height: 88,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1), shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 44),
          ),
          const SizedBox(height: 24),
          Text(title, style: AppTypography.h2.copyWith(color: UiTheme.textPrimary),
            textAlign: TextAlign.center),
          const SizedBox(height: 12),
          Text(message, style: AppTypography.bodyMedium.copyWith(
            color: UiTheme.textSecondary, height: 1.5),
            textAlign: TextAlign.center),
          if (extra != null) extra!,
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity, height: 52,
            child: ElevatedButton(
              onPressed: onAction,
              style: UiTheme.primaryBtn,
              child: Text(actionLabel),
            ),
          ),
        ]),
      )),
    );
  }
}
