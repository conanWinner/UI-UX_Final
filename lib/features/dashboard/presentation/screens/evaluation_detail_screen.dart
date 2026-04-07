import 'package:flutter/material.dart';
import '../../mock/dashboard_mock.dart';

class EvaluationDetailScreen extends StatelessWidget {
  const EvaluationDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final data = DashboardMock.scanResult;
    final isViolation = data['result'] == 1;
    final color = isViolation ? Colors.red : Colors.green;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0E1A), elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Chi tiết đánh giá', style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(icon: const Icon(Icons.share_outlined, color: Colors.white), onPressed: () {}),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Result banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: color.withValues(alpha: 0.3)),
            ),
            child: Column(children: [
              Icon(isViolation ? Icons.dangerous : Icons.verified_user,
                color: color, size: 48),
              const SizedBox(height: 12),
              Text('${data['domain']}', style: const TextStyle(
                color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold,
              )),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(20),
                ),
                child: Text(isViolation ? '⚠️ VI PHẠM' : '✅ AN TOÀN',
                  style: TextStyle(color: color, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 8),
              Text('${data['typeDomain']}', style: const TextStyle(color: Color(0xFF8892A4))),
            ]),
          ),
          const SizedBox(height: 20),

          // Technical details
          _section('Thông tin kỹ thuật', [
            _row('Mô hình', '${data['modelUsed']}'),
            _row('Cập nhật', '${data['lastUpdate']}'),
            _row('Trạng thái', data['isActive'] == 1 ? 'Đang hoạt động' : 'Không hoạt động'),
            _row('Entropy', '${data['entropy']}'),
            _row('Độ dài domain', '${data['domainLength']} ký tự'),
          ]),
          const SizedBox(height: 16),

          // Recheck probabilities
          _section('Xác suất kiểm tra lại', [
            _probabilityBar('An toàn', (data['probabilities_recheck'] as List)[0] as double, Colors.green),
            _probabilityBar('Vi phạm', (data['probabilities_recheck'] as List)[1] as double, Colors.red),
          ]),
          const SizedBox(height: 16),

          // Flag segment
          if (data['flagSegment'] != null && (data['flagSegment'] as String).isNotEmpty) ...[
            const Text('Đoạn nội dung vi phạm', style: TextStyle(
              color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold,
            )),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.red.withValues(alpha: 0.2)),
              ),
              child: Text('"${data['flagSegment']}"',
                style: const TextStyle(color: Color(0xFFFFCDD2), fontStyle: FontStyle.italic)),
            ),
            const SizedBox(height: 16),
          ],

          // Keywords
          const Text('Từ khóa phát hiện', style: TextStyle(
            color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold,
          )),
          const SizedBox(height: 8),
          ...(data['matchedKeywords'] as List).map((kw) => _keywordChip(kw as Map)),
          const SizedBox(height: 16),

          // Note
          _section('Ghi chú', [
            _row('Kết quả', '${data['note']}'),
          ]),
          const SizedBox(height: 24),

          // Actions
          Row(children: [
            Expanded(child: OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.flag_outlined, size: 18),
              label: const Text('Báo cáo sai'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.orange,
                side: const BorderSide(color: Colors.orange),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            )),
            const SizedBox(width: 12),
            Expanded(child: ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.add_circle_outline, size: 18),
              label: const Text('Thêm whitelist'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00E5FF), foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            )),
          ]),
        ]),
      ),
    );
  }

  Widget _section(String title, List<Widget> children) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(
        color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold,
      )),
      const SizedBox(height: 8),
      Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1A2340),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF2A3550)),
        ),
        child: Column(children: children),
      ),
    ]);
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: const TextStyle(color: Color(0xFF8892A4))),
        Flexible(child: Text(value, style: const TextStyle(color: Colors.white),
          textAlign: TextAlign.right)),
      ]),
    );
  }

  Widget _probabilityBar(String label, double value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(label, style: const TextStyle(color: Color(0xFF8892A4))),
          Text('${(value * 100).toStringAsFixed(1)}%', style: TextStyle(color: color, fontWeight: FontWeight.bold)),
        ]),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: value, minHeight: 6,
            backgroundColor: const Color(0xFF2A3550),
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
      ]),
    );
  }

  Widget _keywordChip(Map kw) {
    final level = kw['violation_level'] as int;
    final color = level == 0 ? Colors.grey : (level == 1 ? Colors.orange : Colors.red);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1A2340),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 10),
        Expanded(child: Text('${kw['keyword']}', style: const TextStyle(color: Colors.white))),
        Text('${kw['category']}', style: const TextStyle(color: Color(0xFF8892A4), fontSize: 12)),
      ]),
    );
  }
}
