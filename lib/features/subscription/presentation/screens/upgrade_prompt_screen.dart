import 'package:flutter/material.dart';
import '../../../../app/theme/typography.dart';
import '../../../ui_hub/ui_theme.dart';
import 'pricing_screen.dart';

/// Popup/screen hiển thị khi user chạm giới hạn Free
class UpgradePromptScreen extends StatelessWidget {
  final String feature; // tính năng bị giới hạn
  const UpgradePromptScreen({super.key, this.feature = 'AI Agent'});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: UiTheme.appBar(context, 'Nâng cấp để tiếp tục'),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          const SizedBox(height: 20),
          Container(
            width: 88, height: 88,
            decoration: BoxDecoration(color: UiTheme.primaryLight, shape: BoxShape.circle),
            child: const Icon(Icons.workspace_premium_rounded, color: UiTheme.primary, size: 48),
          ),
          const SizedBox(height: 24),
          Text('Tính năng Pro', style: AppTypography.h2.copyWith(color: UiTheme.textPrimary)),
          const SizedBox(height: 8),
          Text(
            '$feature chỉ dành cho người dùng Pro.\nNâng cấp để sử dụng không giới hạn.',
            style: AppTypography.bodyMedium.copyWith(color: UiTheme.textSecondary, height: 1.5),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: UiTheme.cardDecoration,
            child: Column(children: [
              _benefit(Icons.search_rounded, '100 lượt quét/ngày', 'Thay vì 20 lượt'),
              _benefit(Icons.psychology_rounded, '5 lượt AI Agent/ngày', 'Phân tích sâu website'),
              _benefit(Icons.history_rounded, 'Lịch sử không giới hạn', 'Xem lại mọi kết quả'),
              _benefit(Icons.download_rounded, 'Export kết quả', 'CSV và Excel'),
            ]),
          ),
          const Spacer(),

          SizedBox(
            width: double.infinity, height: 52,
            child: ElevatedButton(
              onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const PricingScreen())),
              style: UiTheme.primaryBtn,
              child: const Text('Xem gói Pro - từ 49.000đ/tháng'),
            ),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Không, cảm ơn',
              style: AppTypography.labelMedium.copyWith(color: UiTheme.textSecondary)),
          ),
        ]),
      ),
    );
  }

  Widget _benefit(IconData icon, String title, String sub) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Row(children: [
      Container(
        width: 36, height: 36,
        decoration: BoxDecoration(color: UiTheme.primaryLight, borderRadius: BorderRadius.circular(8)),
        child: Icon(icon, color: UiTheme.primary, size: 18),
      ),
      const SizedBox(width: 12),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: AppTypography.labelMedium.copyWith(color: UiTheme.textPrimary)),
        Text(sub, style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary)),
      ]),
    ]),
  );
}
