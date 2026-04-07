import 'package:flutter/material.dart';
import '../../../../app/theme/typography.dart';
import '../../../ui_hub/ui_theme.dart';

class CancelSubscriptionScreen extends StatefulWidget {
  const CancelSubscriptionScreen({super.key});
  @override
  State<CancelSubscriptionScreen> createState() => _CancelSubscriptionScreenState();
}

class _CancelSubscriptionScreenState extends State<CancelSubscriptionScreen> {
  String? _reason;
  bool _loading = false;
  bool _cancelled = false;

  final _reasons = [
    'Quá đắt',
    'Không dùng đủ tính năng',
    'Tìm được dịch vụ khác',
    'Chỉ dùng thử',
    'Lý do khác',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: UiTheme.appBar(context, 'Hủy gói Pro'),
      body: _cancelled ? _buildSuccess() : _buildForm(),
    );
  }

  Widget _buildForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Warning
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: UiTheme.danger.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: UiTheme.danger.withValues(alpha: 0.2)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(Icons.warning_amber_rounded, color: UiTheme.danger, size: 20),
              const SizedBox(width: 8),
              Text('Bạn sẽ mất các quyền lợi sau:', style: AppTypography.labelMedium.copyWith(color: UiTheme.danger)),
            ]),
            const SizedBox(height: 10),
            ...[
              'Giảm xuống 20 lượt quét/ngày',
              'Không còn AI Agent',
              'Lịch sử bị giới hạn 7 ngày',
            ].map((l) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(children: [
                Icon(Icons.remove_circle_outline, color: UiTheme.danger, size: 14),
                const SizedBox(width: 8),
                Text(l, style: AppTypography.bodySmall.copyWith(color: UiTheme.danger)),
              ]),
            )),
          ]),
        ),
        const SizedBox(height: 24),

        Text('Lý do hủy', style: AppTypography.h4.copyWith(color: UiTheme.textPrimary)),
        const SizedBox(height: 12),
        ..._reasons.map((r) => GestureDetector(
          onTap: () => setState(() => _reason = r),
          child: Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _reason == r ? UiTheme.danger.withValues(alpha: 0.05) : UiTheme.bgCard,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _reason == r ? UiTheme.danger : UiTheme.border),
            ),
            child: Row(children: [
              Container(
                width: 20, height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: _reason == r ? UiTheme.danger : UiTheme.border, width: 2),
                  color: _reason == r ? UiTheme.danger : Colors.transparent,
                ),
                child: _reason == r ? const Icon(Icons.check, color: Colors.white, size: 12) : null,
              ),
              const SizedBox(width: 12),
              Text(r, style: AppTypography.bodyMedium.copyWith(color: UiTheme.textPrimary)),
            ]),
          ),
        )),
        const SizedBox(height: 24),

        Text('Gói sẽ tiếp tục hoạt động đến 07/05/2026',
          style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary),
          textAlign: TextAlign.center),
        const SizedBox(height: 16),

        SizedBox(
          width: double.infinity, height: 52,
          child: ElevatedButton(
            onPressed: (_reason == null || _loading) ? null : () async {
              setState(() => _loading = true);
              await Future.delayed(const Duration(seconds: 1));
              setState(() { _loading = false; _cancelled = true; });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: UiTheme.danger, foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              minimumSize: const Size(double.infinity, 52),
            ),
            child: _loading
              ? const SizedBox(width: 20, height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Text('Xác nhận hủy gói'),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity, height: 52,
          child: OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: UiTheme.outlinedBtn,
            child: const Text('Giữ lại gói Pro'),
          ),
        ),
      ]),
    );
  }

  Widget _buildSuccess() => Center(child: Padding(
    padding: const EdgeInsets.all(32),
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(
        width: 88, height: 88,
        decoration: BoxDecoration(color: UiTheme.border, shape: BoxShape.circle),
        child: Icon(Icons.cancel_rounded, color: UiTheme.textSecondary, size: 48),
      ),
      const SizedBox(height: 24),
      Text('Đã hủy gói Pro', style: AppTypography.h2.copyWith(color: UiTheme.textPrimary)),
      const SizedBox(height: 12),
      Text('Gói Pro sẽ tiếp tục hoạt động đến 07/05/2026.\nSau đó tài khoản sẽ về Free.',
        style: AppTypography.bodyMedium.copyWith(color: UiTheme.textSecondary, height: 1.5),
        textAlign: TextAlign.center),
      const SizedBox(height: 40),
      SizedBox(
        width: double.infinity, height: 52,
        child: ElevatedButton(
          onPressed: () => Navigator.pushNamedAndRemoveUntil(context, '/home', (r) => false),
          style: UiTheme.primaryBtn,
          child: const Text('Về trang chủ'),
        ),
      ),
    ]),
  ));
}
