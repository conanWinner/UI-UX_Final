import 'package:flutter/material.dart';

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
      backgroundColor: const Color(0xFF0A0E1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0E1A), elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context)),
        title: const Text('Gửi phản hồi', style: TextStyle(color: Colors.white)),
      ),
      body: _sent ? _buildSuccess() : _buildForm(),
    );
  }

  Widget _buildForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Rating
        const Text('Đánh giá trải nghiệm', style: TextStyle(
          color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold,
        )),
        const SizedBox(height: 16),
        Center(child: Row(mainAxisSize: MainAxisSize.min, children: List.generate(5, (i) =>
          GestureDetector(
            onTap: () => setState(() => _rating = i + 1),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Icon(
                i < _rating ? Icons.star : Icons.star_border,
                color: i < _rating ? Colors.amber : const Color(0xFF4A5568),
                size: 40,
              ),
            ),
          ),
        ))),
        if (_rating > 0) ...[
          const SizedBox(height: 8),
          Center(child: Text(
            ['', 'Rất tệ', 'Tệ', 'Bình thường', 'Tốt', 'Rất tốt'][_rating],
            style: const TextStyle(color: Color(0xFF8892A4)),
          )),
        ],
        const SizedBox(height: 28),

        // Category
        const Text('Danh mục', style: TextStyle(color: Color(0xFF8892A4), fontSize: 13)),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: _categories.map((c) =>
          GestureDetector(
            onTap: () => setState(() => _category = c),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: _category == c ? const Color(0xFF00E5FF) : const Color(0xFF1A2340),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _category == c ? const Color(0xFF00E5FF) : const Color(0xFF2A3550)),
              ),
              child: Text(c, style: TextStyle(
                color: _category == c ? Colors.black : const Color(0xFF8892A4),
                fontWeight: _category == c ? FontWeight.bold : FontWeight.normal,
              )),
            ),
          ),
        ).toList()),
        const SizedBox(height: 24),

        // Message
        const Text('Nội dung phản hồi', style: TextStyle(color: Color(0xFF8892A4), fontSize: 13)),
        const SizedBox(height: 8),
        TextField(
          controller: _msgCtrl,
          maxLines: 5,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Mô tả chi tiết vấn đề hoặc góp ý của bạn...',
            hintStyle: const TextStyle(color: Color(0xFF4A5568)),
            filled: true, fillColor: const Color(0xFF1A2340),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF2A3550))),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF2A3550))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF00E5FF))),
          ),
        ),
        const SizedBox(height: 32),
        SizedBox(
          width: double.infinity, height: 52,
          child: ElevatedButton(
            onPressed: _loading ? null : () async {
              setState(() => _loading = true);
              await Future.delayed(const Duration(seconds: 1));
              setState(() { _loading = false; _sent = true; });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00E5FF), foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: _loading
              ? const SizedBox(width: 20, height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
              : const Text('Gửi phản hồi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
        ),
      ]),
    );
  }

  Widget _buildSuccess() {
    return Center(child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(
          width: 100, height: 100,
          decoration: BoxDecoration(
            color: const Color(0xFF00E5FF).withValues(alpha: 0.1), shape: BoxShape.circle,
          ),
          child: const Icon(Icons.thumb_up_outlined, color: Color(0xFF00E5FF), size: 48),
        ),
        const SizedBox(height: 24),
        const Text('Cảm ơn bạn!', style: TextStyle(
          color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold,
        )),
        const SizedBox(height: 12),
        const Text(
          'Phản hồi của bạn đã được gửi thành công.\nChúng tôi sẽ xem xét và cải thiện ứng dụng.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Color(0xFF8892A4), height: 1.5),
        ),
        const SizedBox(height: 40),
        SizedBox(
          width: double.infinity, height: 52,
          child: ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00E5FF), foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Về trang chủ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
        ),
      ]),
    ));
  }
}
