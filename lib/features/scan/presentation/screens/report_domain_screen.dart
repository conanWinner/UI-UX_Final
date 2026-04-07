import 'package:flutter/material.dart';
import '../../../../app/theme/typography.dart';
import '../../../ui_hub/ui_theme.dart';

class ReportDomainScreen extends StatefulWidget {
  const ReportDomainScreen({super.key});
  @override
  State<ReportDomainScreen> createState() => _ReportDomainScreenState();
}

class _ReportDomainScreenState extends State<ReportDomainScreen> {
  final _domainCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  String _type = 'Cờ bạc';
  bool _loading = false;
  bool _sent = false;

  final _types = ['Cờ bạc', 'Lừa đảo', 'Nội dung 18+', 'Vay tín dụng đen', 'Giả mạo', 'Khác'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: UiTheme.appBar(context, 'Báo cáo domain'),
      body: _sent ? _buildSuccess() : _buildForm(),
    );
  }

  Widget _buildForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: UiTheme.primaryLight, borderRadius: BorderRadius.circular(12)),
          child: Row(children: [
            const Icon(Icons.info_outline, color: UiTheme.primary, size: 18),
            const SizedBox(width: 10),
            Expanded(child: Text(
              'Báo cáo domain nguy hiểm mà hệ thống chưa phát hiện để giúp cải thiện model AI.',
              style: AppTypography.bodySmall.copyWith(color: UiTheme.primary),
            )),
          ]),
        ),
        const SizedBox(height: 20),

        Text('Domain cần báo cáo *', style: AppTypography.labelMedium.copyWith(color: UiTheme.textSecondary)),
        const SizedBox(height: 8),
        TextField(
          controller: _domainCtrl,
          style: AppTypography.bodyMedium.copyWith(color: UiTheme.textPrimary),
          decoration: UiTheme.inputDecoration('example.com', prefix: Icons.link_rounded),
        ),
        const SizedBox(height: 16),

        Text('Loại vi phạm *', style: AppTypography.labelMedium.copyWith(color: UiTheme.textSecondary)),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: _types.map((t) =>
          GestureDetector(
            onTap: () => setState(() => _type = t),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: _type == t ? UiTheme.danger.withValues(alpha: 0.1) : UiTheme.bgCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _type == t ? UiTheme.danger : UiTheme.border),
              ),
              child: Text(t, style: AppTypography.labelMedium.copyWith(
                color: _type == t ? UiTheme.danger : UiTheme.textSecondary)),
            ),
          ),
        ).toList()),
        const SizedBox(height: 16),

        Text('Ghi chú thêm', style: AppTypography.labelMedium.copyWith(color: UiTheme.textSecondary)),
        const SizedBox(height: 8),
        TextField(
          controller: _noteCtrl, maxLines: 4,
          style: AppTypography.bodyMedium.copyWith(color: UiTheme.textPrimary),
          decoration: UiTheme.inputDecoration('Mô tả thêm về domain này...'),
        ),
        const SizedBox(height: 28),

        SizedBox(
          width: double.infinity, height: 52,
          child: ElevatedButton(
            onPressed: _loading ? null : () async {
              setState(() => _loading = true);
              await Future.delayed(const Duration(seconds: 1));
              setState(() { _loading = false; _sent = true; });
            },
            style: UiTheme.primaryBtn,
            child: _loading
              ? const SizedBox(width: 20, height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Text('Gửi báo cáo'),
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
        decoration: BoxDecoration(color: UiTheme.primaryLight, shape: BoxShape.circle),
        child: const Icon(Icons.check_circle_rounded, color: UiTheme.primary, size: 48),
      ),
      const SizedBox(height: 24),
      Text('Báo cáo đã được gửi!', style: AppTypography.h2.copyWith(color: UiTheme.textPrimary)),
      const SizedBox(height: 12),
      Text('Cảm ơn bạn đã đóng góp.\nChúng tôi sẽ xem xét và cập nhật model.',
        style: AppTypography.bodyMedium.copyWith(color: UiTheme.textSecondary, height: 1.5),
        textAlign: TextAlign.center),
      const SizedBox(height: 40),
      SizedBox(
        width: double.infinity, height: 52,
        child: ElevatedButton(
          onPressed: () => Navigator.pop(context),
          style: UiTheme.primaryBtn,
          child: const Text('Xong'),
        ),
      ),
    ]),
  ));
}
