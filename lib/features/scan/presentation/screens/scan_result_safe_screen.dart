import 'package:flutter/material.dart';

class ScanResultSafeScreen extends StatelessWidget {
  const ScanResultSafeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0E1A), elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Kết quả quét', style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(icon: const Icon(Icons.share_outlined, color: Colors.white), onPressed: () {}),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          // Safe banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.green.withValues(alpha: 0.15), Colors.green.withValues(alpha: 0.05)],
                begin: Alignment.topLeft, end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
            ),
            child: Column(children: [
              Container(
                width: 80, height: 80,
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.2), shape: BoxShape.circle,
                ),
                child: const Icon(Icons.verified_user, color: Colors.green, size: 44),
              ),
              const SizedBox(height: 16),
              const Text('AN TOÀN', style: TextStyle(
                color: Colors.green, fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 2,
              )),
              const SizedBox(height: 8),
              const Text('google.com', style: TextStyle(
                color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600,
              )),
              const SizedBox(height: 4),
              const Text('Không phát hiện mối đe dọa',
                style: TextStyle(color: Color(0xFF8892A4))),
            ]),
          ),
          const SizedBox(height: 24),

          // Details
          _infoCard([
            _row('Phân loại', 'Tìm kiếm'),
            _row('Mô hình', 'v2_multitask_segment_hf'),
            _row('Trạng thái', '🟢 Đang hoạt động'),
            _row('Cập nhật', '07/04/2026'),
          ]),
          const SizedBox(height: 16),

          // Probability
          _infoCard([
            _probBar('An toàn', 0.95, Colors.green),
            _probBar('Vi phạm', 0.05, Colors.red),
          ]),
          const SizedBox(height: 24),

          Row(children: [
            Expanded(child: OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.flag_outlined, size: 18),
              label: const Text('Báo cáo sai'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.orange,
                side: const BorderSide(color: Colors.orange),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            )),
            const SizedBox(width: 12),
            Expanded(child: ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.search, size: 18),
              label: const Text('Quét tiếp'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00E5FF), foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            )),
          ]),
        ]),
      ),
    );
  }

  Widget _infoCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A2340),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2A3550)),
      ),
      child: Column(children: children),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: const TextStyle(color: Color(0xFF8892A4))),
        Text(value, style: const TextStyle(color: Colors.white)),
      ]),
    );
  }

  Widget _probBar(String label, double value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(label, style: const TextStyle(color: Color(0xFF8892A4))),
          Text('${(value * 100).toStringAsFixed(1)}%', style: TextStyle(color: color, fontWeight: FontWeight.bold)),
        ]),
        const SizedBox(height: 6),
        ClipRRect(borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(value: value, minHeight: 6,
            backgroundColor: const Color(0xFF2A3550),
            valueColor: AlwaysStoppedAnimation(color))),
      ]),
    );
  }
}
