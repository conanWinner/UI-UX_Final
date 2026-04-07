import 'package:flutter/material.dart';
import '../../../../app/theme/color_schemes.dart';
import '../../../../app/theme/typography.dart';
import '../../../ui_hub/ui_theme.dart';
import 'payment_screen.dart';

class PricingScreen extends StatefulWidget {
  const PricingScreen({super.key});
  @override
  State<PricingScreen> createState() => _PricingScreenState();
}

class _PricingScreenState extends State<PricingScreen> {
  bool _yearly = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: UiTheme.appBar(context, 'Nâng cấp tài khoản'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          // Toggle monthly/yearly
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: UiTheme.border, borderRadius: BorderRadius.circular(12),
            ),
            child: Row(children: [
              Expanded(child: GestureDetector(
                onTap: () => setState(() => _yearly = false),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: !_yearly ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: !_yearly ? UiTheme.cardShadow : null,
                  ),
                  child: Center(child: Text('Hàng tháng',
                    style: AppTypography.labelMedium.copyWith(
                      color: !_yearly ? UiTheme.textPrimary : UiTheme.textSecondary))),
                ),
              )),
              Expanded(child: GestureDetector(
                onTap: () => setState(() => _yearly = true),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: _yearly ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: _yearly ? UiTheme.cardShadow : null,
                  ),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text('Hàng năm',
                      style: AppTypography.labelMedium.copyWith(
                        color: _yearly ? UiTheme.textPrimary : UiTheme.textSecondary)),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.success10, borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text('-33%', style: AppTypography.labelSmall.copyWith(
                        color: UiTheme.success, fontWeight: FontWeight.bold)),
                    ),
                  ]),
                ),
              )),
            ]),
          ),
          const SizedBox(height: 24),

          // Free plan
          _planCard(
            name: 'Free',
            price: '0đ',
            period: '',
            color: UiTheme.textSecondary,
            isCurrent: true,
            features: [
              _feature('20 lượt quét/ngày', true),
              _feature('Bubble protection', true),
              _feature('Lịch sử 7 ngày', true),
              _feature('AI Agent', false),
              _feature('Export kết quả', false),
            ],
            onTap: null,
          ),
          const SizedBox(height: 16),

          // Pro plan
          _planCard(
            name: 'Pro',
            price: _yearly ? '399.000đ' : '49.000đ',
            period: _yearly ? '/năm' : '/tháng',
            color: UiTheme.primary,
            isCurrent: false,
            badge: _yearly ? 'Tiết kiệm 189.000đ' : null,
            features: [
              _feature('100 lượt quét/ngày', true),
              _feature('Bubble protection nâng cao', true),
              _feature('Lịch sử không giới hạn', true),
              _feature('5 lượt AI Agent/ngày', true),
              _feature('Export kết quả (CSV, Excel)', true),
            ],
            onTap: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => PaymentScreen(yearly: _yearly))),
          ),
          const SizedBox(height: 24),

          // Feature comparison
          Text('So sánh chi tiết', style: AppTypography.h4.copyWith(color: UiTheme.textPrimary)),
          const SizedBox(height: 12),
          _comparisonTable(),
          const SizedBox(height: 24),

          // FAQ
          Text('Câu hỏi thường gặp', style: AppTypography.h4.copyWith(color: UiTheme.textPrimary)),
          const SizedBox(height: 12),
          _faqItem('Tôi có thể hủy bất cứ lúc nào không?',
            'Có, bạn có thể hủy gói Pro bất cứ lúc nào. Gói sẽ tiếp tục hoạt động đến hết kỳ thanh toán.'),
          _faqItem('Thanh toán qua kênh nào?',
            'Hỗ trợ MoMo, ZaloPay, thẻ ngân hàng nội địa và quốc tế.'),
          _faqItem('Dữ liệu của tôi có an toàn không?',
            'Tất cả dữ liệu được mã hóa và không chia sẻ với bên thứ ba.'),
        ]),
      ),
    );
  }

  Widget _planCard({
    required String name, required String price, required String period,
    required Color color, required bool isCurrent, required List<Widget> features,
    VoidCallback? onTap, String? badge,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: UiTheme.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isCurrent ? UiTheme.border : color, width: isCurrent ? 1 : 2),
        boxShadow: isCurrent ? null : UiTheme.cardShadow,
      ),
      child: Column(children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isCurrent ? UiTheme.bg : color.withValues(alpha: 0.06),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
          ),
          child: Row(children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text(name, style: AppTypography.h3.copyWith(color: isCurrent ? UiTheme.textSecondary : color)),
                if (badge != null) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: UiTheme.success, borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(badge, style: AppTypography.labelSmall.copyWith(color: Colors.white)),
                  ),
                ],
              ]),
              const SizedBox(height: 4),
              Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(price, style: AppTypography.h1.copyWith(color: isCurrent ? UiTheme.textSecondary : color)),
                if (period.isNotEmpty)
                  Text(period, style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary)),
              ]),
            ]),
            const Spacer(),
            if (isCurrent)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: UiTheme.border, borderRadius: BorderRadius.circular(20),
                ),
                child: Text('Hiện tại', style: AppTypography.labelSmall.copyWith(color: UiTheme.textSecondary)),
              ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            ...features,
            if (onTap != null) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity, height: 48,
                child: ElevatedButton(
                  onPressed: onTap,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: color, foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text('Nâng cấp lên Pro', style: AppTypography.labelLarge.copyWith(color: Colors.white)),
                ),
              ),
            ],
          ]),
        ),
      ]),
    );
  }

  Widget _feature(String label, bool included) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(children: [
      Icon(included ? Icons.check_circle_rounded : Icons.cancel_rounded,
        color: included ? UiTheme.success : UiTheme.textHint, size: 18),
      const SizedBox(width: 10),
      Text(label, style: AppTypography.bodyMedium.copyWith(
        color: included ? UiTheme.textPrimary : UiTheme.textHint)),
    ]),
  );

  Widget _comparisonTable() {
    final rows = [
      ['Lượt quét/ngày', '20', '100'],
      ['AI Agent/ngày', '0', '5'],
      ['Lịch sử scan', '7 ngày', 'Không giới hạn'],
      ['Export kết quả', '✗', '✓'],
      ['Bubble protection', '✓', '✓ Nâng cao'],
    ];
    return Container(
      decoration: UiTheme.cardDecoration,
      child: Column(children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: UiTheme.bg, borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
          ),
          child: Row(children: [
            Expanded(child: Text('Tính năng', style: AppTypography.labelMedium.copyWith(color: UiTheme.textSecondary))),
            SizedBox(width: 70, child: Center(child: Text('Free', style: AppTypography.labelMedium.copyWith(color: UiTheme.textSecondary)))),
            SizedBox(width: 70, child: Center(child: Text('Pro', style: AppTypography.labelMedium.copyWith(color: UiTheme.primary)))),
          ]),
        ),
        ...rows.asMap().entries.map((e) => Column(children: [
          if (e.key > 0) Divider(height: 1, color: UiTheme.border),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(children: [
              Expanded(child: Text(e.value[0], style: AppTypography.bodyMedium.copyWith(color: UiTheme.textPrimary))),
              SizedBox(width: 70, child: Center(child: Text(e.value[1], style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary)))),
              SizedBox(width: 70, child: Center(child: Text(e.value[2], style: AppTypography.bodySmall.copyWith(color: UiTheme.primary, fontWeight: FontWeight.w600)))),
            ]),
          ),
        ])),
      ]),
    );
  }

  Widget _faqItem(String q, String a) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: UiTheme.sectionDecoration,
      child: ExpansionTile(
        title: Text(q, style: AppTypography.labelMedium.copyWith(color: UiTheme.textPrimary)),
        iconColor: UiTheme.primary,
        collapsedIconColor: UiTheme.textSecondary,
        children: [Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Text(a, style: AppTypography.bodyMedium.copyWith(color: UiTheme.textSecondary, height: 1.5)),
        )],
      ),
    );
  }
}
