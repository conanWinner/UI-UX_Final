import 'package:flutter/material.dart';
import '../../../../app/theme/color_schemes.dart';
import '../../../../app/theme/typography.dart';
import '../../../ui_hub/ui_theme.dart';
import 'payment_success_screen.dart';

class PaymentScreen extends StatefulWidget {
  final bool yearly;
  const PaymentScreen({super.key, required this.yearly});
  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String _method = 'momo';
  bool _loading = false;

  String get _price => widget.yearly ? '399.000đ' : '49.000đ';
  String get _period => widget.yearly ? '/năm' : '/tháng';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: UiTheme.appBar(context, 'Thanh toán'),
      body: Column(children: [
        Expanded(child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Order summary
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: AppGradients.gradientPrimaryLinear,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(children: [
                Container(
                  width: 48, height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.workspace_premium_rounded, color: Colors.white, size: 26),
                ),
                const SizedBox(width: 14),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('ShieldNet Pro', style: AppTypography.h4.copyWith(color: Colors.white)),
                  Text(widget.yearly ? 'Gói năm - Tiết kiệm 33%' : 'Gói tháng',
                    style: AppTypography.bodySmall.copyWith(color: Colors.white70)),
                ])),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text(_price, style: AppTypography.h3.copyWith(color: Colors.white)),
                  Text(_period, style: AppTypography.bodySmall.copyWith(color: Colors.white70)),
                ]),
              ]),
            ),
            const SizedBox(height: 24),

            Text('Phương thức thanh toán',
              style: AppTypography.h4.copyWith(color: UiTheme.textPrimary)),
            const SizedBox(height: 12),
            _methodCard('momo', 'MoMo', Icons.account_balance_wallet_rounded, const Color(0xFFAE2070)),
            const SizedBox(height: 8),
            _methodCard('zalopay', 'ZaloPay', Icons.payment_rounded, const Color(0xFF0068FF)),
            const SizedBox(height: 8),
            _methodCard('bank', 'Thẻ ngân hàng', Icons.credit_card_rounded, UiTheme.primary),
            const SizedBox(height: 24),

            // Terms
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: UiTheme.primaryLight, borderRadius: BorderRadius.circular(12),
              ),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(Icons.info_outline, color: UiTheme.primary, size: 16),
                const SizedBox(width: 8),
                Expanded(child: Text(
                  'Bằng cách thanh toán, bạn đồng ý với Điều khoản dịch vụ. Gói sẽ tự động gia hạn trừ khi bạn hủy trước ngày hết hạn.',
                  style: AppTypography.bodySmall.copyWith(color: UiTheme.primary, height: 1.5),
                )),
              ]),
            ),
          ]),
        )),

        // Bottom bar
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: UiTheme.bgCard,
            border: Border(top: BorderSide(color: UiTheme.border)),
          ),
          child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Tổng thanh toán', style: AppTypography.bodyMedium.copyWith(color: UiTheme.textSecondary)),
              Text(_price, style: AppTypography.h3.copyWith(color: UiTheme.primary)),
            ]),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity, height: 52,
              child: ElevatedButton(
                onPressed: _loading ? null : () async {
                  setState(() => _loading = true);
                  await Future.delayed(const Duration(seconds: 2));
                  setState(() => _loading = false);
                  if (mounted) Navigator.pushReplacement(context,
                    MaterialPageRoute(builder: (_) => const PaymentSuccessScreen()));
                },
                style: UiTheme.primaryBtn,
                child: _loading
                  ? const SizedBox(width: 20, height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Text('Thanh toán $_price'),
              ),
            ),
          ]),
        ),
      ]),
    );
  }

  Widget _methodCard(String id, String label, IconData icon, Color color) {
    final selected = _method == id;
    return GestureDetector(
      onTap: () => setState(() => _method = id),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.05) : UiTheme.bgCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? color : UiTheme.border, width: selected ? 2 : 1),
        ),
        child: Row(children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: AppTypography.labelLarge.copyWith(color: UiTheme.textPrimary))),
          Container(
            width: 20, height: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: selected ? color : UiTheme.border, width: 2),
              color: selected ? color : Colors.transparent,
            ),
            child: selected ? const Icon(Icons.check, color: Colors.white, size: 12) : null,
          ),
        ]),
      ),
    );
  }
}
