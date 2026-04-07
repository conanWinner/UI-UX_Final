import 'package:flutter/material.dart';
import '../../../../app/theme/typography.dart';
import '../../../ui_hub/ui_theme.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});
  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  int _rating = 0;
  final _msgCtrl = TextEditingController();
  String _category = 'Tính năng';
  bool _loading = false;
  bool _sent = false;
  final _categories = ['Tính năng', 'Giao diện', 'Hiệu suất', 'Lỗi', 'Khác'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: UiTheme.appBar(context, 'Gửi phản hồi'),
      body: _sent ? _buildSuccess() : _buildForm(),
    );
  }

  Widget _buildForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Đánh giá trải nghiệm',
          style: AppTypography.h4.copyWith(color: UiTheme.textPrimary)),
        const SizedBox(height: 16),
        Center(child: Row(mainAxisSize: MainAxisSize.min, children: List.generate(5, (i) =>
          GestureDetector(
            onTap: () => setState(() => _rating = i + 1),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Icon(i < _rating ? Icons.star_rounded : Icons.star_border_rounded,
                color: i < _rating ? UiTheme.warning : UiTheme.border, size: 40),
            ),
          ),
        ))),
        if (_rating > 0) ...[
          const SizedBox(height: 8),
          Center(child: Text(
            ['', 'Rất tệ', 'Tệ', 'Bình thường', 'Tốt', 'Rất tốt'][_rating],
            style: AppTypography.bodyMedium.copyWith(color: UiTheme.textSecondary),
          )),
        ],
        const SizedBox(height: 28),

        Text('Danh mục', style: AppTypography.labelMedium.copyWith(color: UiTheme.textSecondary)),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: _categories.map((c) =>
          GestureDetector(
            onTap: () => setState(() => _category = c),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: _category == c ? UiTheme.primary : UiTheme.bgCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _category == c ? UiTheme.primary : UiTheme.border),
              ),
              child: Text(c, style: AppTypography.labelMedium.copyWith(
                color: _category == c ? Colors.white : UiTheme.textSecondary,
              )),
            ),
          ),
        ).toList()),
        const SizedBox(height: 24),

        Text('Nội dung phản hồi', style: AppTypography.labelMedium.copyWith(color: UiTheme.textSecondary)),
        const SizedBox(height: 8),
        TextField(
          controller: _msgCtrl, maxLines: 5,
          style: AppTypography.bodyMedium.copyWith(color: UiTheme.textPrimary),
          decoration: UiTheme.inputDecoration('Mô tả chi tiết vấn đề hoặc góp ý của bạn...'),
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
              : const Text('Gửi phản hồi'),
          ),
        ),
      ]),
    );
  }

  Widget _buildSuccess() => Center(child: Padding(
    padding: const EdgeInsets.all(24),
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(
        width: 88, height: 88,
        decoration: BoxDecoration(color: UiTheme.primaryLight, shape: BoxShape.circle),
        child: const Icon(Icons.thumb_up_outlined, color: UiTheme.primary, size: 44),
      ),
      const SizedBox(height: 24),
      Text('Cảm ơn bạn!', style: AppTypography.h2.copyWith(color: UiTheme.textPrimary)),
      const SizedBox(height: 12),
      Text(
        'Phản hồi của bạn đã được gửi thành công.\nChúng tôi sẽ xem xét và cải thiện ứng dụng.',
        textAlign: TextAlign.center,
        style: AppTypography.bodyMedium.copyWith(color: UiTheme.textSecondary, height: 1.5),
      ),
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
