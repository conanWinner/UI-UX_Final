import 'package:flutter/material.dart';
import '../../../dashboard/mock/dashboard_mock.dart';

class QuotaScreen extends StatelessWidget {
  const QuotaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final quota = DashboardMock.quota;
    final normal = quota['normal'] as Map;
    final agent = quota['agent'] as Map;
    final resetSecs = quota['resets_in_seconds'] as int;
    final hours = resetSecs ~/ 3600;
    final mins = (resetSecs % 3600) ~/ 60;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0E1A), elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context)),
        title: const Text('Hạn mức sử dụng', style: TextStyle(color: Colors.white)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Reset timer
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF1A2340),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF2A3550)),
            ),
            child: Row(children: [
              const Icon(Icons.timer_outlined, color: Color(0xFF00E5FF), size: 20),
              const SizedBox(width: 10),
              Text('Reset sau: ${hours}h ${mins}m',
                style: const TextStyle(color: Colors.white)),
              const Spacer(),
              Container(
                width: 8, height: 8,
                decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              const Text('Đang hoạt động', style: TextStyle(color: Colors.green, fontSize: 12)),
            ]),
          ),
          const SizedBox(height: 20),

          const Text('Đánh giá thường', style: TextStyle(
            color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold,
          )),
          const SizedBox(height: 12),
          _quotaCard(
            used: normal['used'] as int,
            limit: normal['limit'] as int,
            remaining: normal['remaining'] as int,
            color: const Color(0xFF00E5FF),
            icon: Icons.search,
            description: 'Quét domain đơn lẻ và batch file',
          ),
          const SizedBox(height: 20),

          const Text('AI Agent', style: TextStyle(
            color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold,
          )),
          const SizedBox(height: 12),
          _quotaCard(
            used: agent['used'] as int,
            limit: agent['limit'] as int,
            remaining: agent['remaining'] as int,
            color: Colors.purple,
            icon: Icons.psychology,
            description: 'Phân tích sâu nội dung website bằng AI',
          ),
          const SizedBox(height: 24),

          // Rate limit warning
          if ((agent['remaining'] as int) <= 1)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
              ),
              child: Row(children: [
                const Icon(Icons.warning_amber, color: Colors.orange, size: 20),
                const SizedBox(width: 10),
                const Expanded(child: Text(
                  'Hạn mức AI Agent sắp hết. Nâng cấp tài khoản để sử dụng không giới hạn.',
                  style: TextStyle(color: Colors.orange, fontSize: 13),
                )),
              ]),
            ),
          const SizedBox(height: 16),

          // Upgrade CTA
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1A2340), Color(0xFF0D1526)],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF00E5FF).withValues(alpha: 0.3)),
            ),
            child: Column(children: [
              const Icon(Icons.rocket_launch, color: Color(0xFF00E5FF), size: 32),
              const SizedBox(height: 12),
              const Text('Nâng cấp tài khoản', style: TextStyle(
                color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold,
              )),
              const SizedBox(height: 8),
              const Text('Không giới hạn lượt quét, ưu tiên xử lý',
                style: TextStyle(color: Color(0xFF8892A4), fontSize: 13)),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00E5FF), foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('Liên hệ nâng cấp', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _quotaCard({
    required int used, required int limit, required int remaining,
    required Color color, required IconData icon, required String description,
  }) {
    final progress = used / limit;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A2340),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2A3550)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('$remaining còn lại', style: TextStyle(
              color: color, fontSize: 18, fontWeight: FontWeight.bold,
            )),
            Text(description, style: const TextStyle(color: Color(0xFF8892A4), fontSize: 12)),
          ]),
        ]),
        const SizedBox(height: 16),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress, minHeight: 8,
            backgroundColor: const Color(0xFF2A3550),
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
        const SizedBox(height: 8),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Đã dùng: $used', style: const TextStyle(color: Color(0xFF8892A4), fontSize: 12)),
          Text('Giới hạn: $limit', style: const TextStyle(color: Color(0xFF8892A4), fontSize: 12)),
        ]),
      ]),
    );
  }
}
