import 'package:flutter/material.dart';
import '../../mock/dashboard_mock.dart';
import 'evaluation_list_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final stats = DashboardMock.stats;
    final quota = DashboardMock.quota;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0E1A),
        elevation: 0,
        title: const Text('Dashboard', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(icon: const Icon(Icons.notifications_outlined, color: Colors.white), onPressed: () {}),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Period selector
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF1A2340),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFF2A3550)),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.calendar_today, color: Color(0xFF8892A4), size: 16),
              const SizedBox(width: 8),
              Text('${stats['period_days']} ngày gần nhất',
                style: const TextStyle(color: Color(0xFF8892A4), fontSize: 13)),
              const Icon(Icons.arrow_drop_down, color: Color(0xFF8892A4)),
            ]),
          ),
          const SizedBox(height: 20),

          // Stats cards
          Row(children: [
            Expanded(child: _statCard('Tổng quét', '${stats['total_evaluated']}',
              Icons.search, const Color(0xFF00E5FF))),
            const SizedBox(width: 12),
            Expanded(child: _statCard('Vi phạm', '${stats['total_violations']}',
              Icons.warning_amber, Colors.red)),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _statCard('Tỷ lệ vi phạm', '${stats['violation_ratio']}',
              Icons.pie_chart, Colors.orange)),
            const SizedBox(width: 12),
            Expanded(child: _statCard('An toàn', '${(stats['total_evaluated'] as int) - (stats['total_violations'] as int)}',
              Icons.check_circle, Colors.green)),
          ]),
          const SizedBox(height: 24),

          // Quota
          const Text('Hạn mức hôm nay', style: TextStyle(
            color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold,
          )),
          const SizedBox(height: 12),
          _quotaCard('Đánh giá thường', quota['normal'] as Map, const Color(0xFF00E5FF)),
          const SizedBox(height: 8),
          _quotaCard('AI Agent', quota['agent'] as Map, Colors.purple),
          const SizedBox(height: 24),

          // By type
          const Text('Phân loại vi phạm', style: TextStyle(
            color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold,
          )),
          const SizedBox(height: 12),
          ...(stats['by_type'] as List).map((t) => _typeRow(t as Map)),
          const SizedBox(height: 24),

          // Recent evaluations
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Đánh giá gần đây', style: TextStyle(
              color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold,
            )),
            TextButton(
              onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const EvaluationListScreen())),
              child: const Text('Xem tất cả', style: TextStyle(color: Color(0xFF00E5FF))),
            ),
          ]),
          const SizedBox(height: 8),
          ...DashboardMock.evaluations.take(3).map((e) => _evalItem(e)),
        ]),
      ),
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color) {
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
            child: Icon(icon, color: color, size: 18),
          ),
        ]),
        const SizedBox(height: 12),
        Text(value, style: const TextStyle(
          color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold,
        )),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Color(0xFF8892A4), fontSize: 12)),
      ]),
    );
  }

  Widget _quotaCard(String label, Map quota, Color color) {
    final used = quota['used'] as int;
    final limit = quota['limit'] as int;
    final remaining = quota['remaining'] as int;
    final progress = used / limit;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A2340),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2A3550)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
          Text('$remaining còn lại', style: TextStyle(color: color, fontSize: 13)),
        ]),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress, minHeight: 6,
            backgroundColor: const Color(0xFF2A3550),
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
        const SizedBox(height: 6),
        Text('$used / $limit đã dùng', style: const TextStyle(color: Color(0xFF8892A4), fontSize: 12)),
      ]),
    );
  }

  Widget _typeRow(Map type) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1A2340),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF2A3550)),
      ),
      child: Row(children: [
        Container(width: 8, height: 8, decoration: const BoxDecoration(
          color: Colors.red, shape: BoxShape.circle,
        )),
        const SizedBox(width: 12),
        Expanded(child: Text('${type['type__name']}',
          style: const TextStyle(color: Colors.white))),
        Text('${type['count']} domain',
          style: const TextStyle(color: Color(0xFF8892A4), fontSize: 13)),
      ]),
    );
  }

  Widget _evalItem(Map eval) {
    final isSafe = eval['result'] == 0;
    final color = isSafe ? Colors.green : Colors.red;
    final icon = isSafe ? Icons.check_circle : Icons.warning_amber;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1A2340),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF2A3550)),
      ),
      child: Row(children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${eval['domain_name']}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
          Text('${eval['type_name']}', style: const TextStyle(color: Color(0xFF8892A4), fontSize: 12)),
        ])),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6),
          ),
          child: Text(isSafe ? 'An toàn' : 'Vi phạm',
            style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
        ),
      ]),
    );
  }
}
