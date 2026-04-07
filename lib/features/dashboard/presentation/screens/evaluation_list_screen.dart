import 'package:flutter/material.dart';
import '../../mock/dashboard_mock.dart';
import 'evaluation_detail_screen.dart';

class EvaluationListScreen extends StatefulWidget {
  const EvaluationListScreen({super.key});

  @override
  State<EvaluationListScreen> createState() => _EvaluationListScreenState();
}

class _EvaluationListScreenState extends State<EvaluationListScreen> {
  String _filter = 'all';
  final _searchCtrl = TextEditingController();

  List get _filtered {
    var list = DashboardMock.evaluations;
    if (_filter == 'safe') list = list.where((e) => e['result'] == 0).toList();
    if (_filter == 'violation') list = list.where((e) => e['result'] != 0).toList();
    if (_searchCtrl.text.isNotEmpty) {
      list = list.where((e) =>
        (e['domain_name'] as String).contains(_searchCtrl.text)).toList();
    }
    return list;
  }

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
        title: const Text('Danh sách đánh giá', style: TextStyle(color: Colors.white)),
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            TextField(
              controller: _searchCtrl,
              onChanged: (_) => setState(() {}),
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search, color: Color(0xFF8892A4)),
                hintText: 'Tìm kiếm domain...',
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
            const SizedBox(height: 12),
            Row(children: [
              _filterChip('Tất cả', 'all'),
              const SizedBox(width: 8),
              _filterChip('An toàn', 'safe'),
              const SizedBox(width: 8),
              _filterChip('Vi phạm', 'violation'),
            ]),
          ]),
        ),
        Expanded(
          child: _filtered.isEmpty
            ? _buildEmpty()
            : ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _filtered.length,
                itemBuilder: (_, i) => _evalCard(_filtered[i]),
              ),
        ),
      ]),
    );
  }

  Widget _filterChip(String label, String value) {
    final active = _filter == value;
    return GestureDetector(
      onTap: () => setState(() => _filter = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF00E5FF) : const Color(0xFF1A2340),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: active ? const Color(0xFF00E5FF) : const Color(0xFF2A3550)),
        ),
        child: Text(label, style: TextStyle(
          color: active ? Colors.black : const Color(0xFF8892A4),
          fontSize: 13, fontWeight: active ? FontWeight.bold : FontWeight.normal,
        )),
      ),
    );
  }

  Widget _evalCard(Map eval) {
    final isSafe = eval['result'] == 0;
    final color = isSafe ? Colors.green : (eval['result'] == 21 ? Colors.orange : Colors.red);
    final label = isSafe ? 'An toàn' : (eval['result'] == 21 ? 'Cảnh báo' : 'Vi phạm');

    return GestureDetector(
      onTap: () => Navigator.push(context,
        MaterialPageRoute(builder: (_) => const EvaluationDetailScreen())),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF1A2340),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF2A3550)),
        ),
        child: Row(children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(isSafe ? Icons.check_circle : Icons.warning_amber, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${eval['domain_name']}', style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            Text('${eval['type_name']} • ${eval['model_used']}',
              style: const TextStyle(color: Color(0xFF8892A4), fontSize: 12)),
          ])),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6),
              ),
              child: Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 4),
            const Icon(Icons.arrow_forward_ios, color: Color(0xFF4A5568), size: 12),
          ]),
        ]),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Icon(Icons.search_off, color: Color(0xFF4A5568), size: 64),
      const SizedBox(height: 16),
      const Text('Không tìm thấy kết quả', style: TextStyle(color: Color(0xFF8892A4), fontSize: 16)),
    ]));
  }
}
