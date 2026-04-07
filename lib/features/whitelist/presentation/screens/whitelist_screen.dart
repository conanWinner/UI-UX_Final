import 'package:flutter/material.dart';
import '../../../dashboard/mock/dashboard_mock.dart';

class WhitelistScreen extends StatefulWidget {
  const WhitelistScreen({super.key});
  @override
  State<WhitelistScreen> createState() => _WhitelistScreenState();
}

class _WhitelistScreenState extends State<WhitelistScreen> {
  late List<Map> _list;

  @override
  void initState() {
    super.initState();
    _list = List<Map>.from(DashboardMock.whitelist);
  }

  void _delete(int id) {
    setState(() => _list.removeWhere((e) => e['id'] == id));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Đã xóa khỏi whitelist'), backgroundColor: Colors.green),
    );
  }

  void _showAddDialog() {
    final ctrl = TextEditingController();
    showDialog(context: context, builder: (_) => AlertDialog(
      backgroundColor: const Color(0xFF1A2340),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text('Thêm domain', style: TextStyle(color: Colors.white)),
      content: TextField(
        controller: ctrl,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: 'example.com',
          hintStyle: const TextStyle(color: Color(0xFF4A5568)),
          filled: true, fillColor: const Color(0xFF0A0E1A),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFF2A3550))),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFF2A3550))),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFF00E5FF))),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context),
          child: const Text('Hủy', style: TextStyle(color: Color(0xFF8892A4)))),
        ElevatedButton(
          onPressed: () {
            if (ctrl.text.isNotEmpty) {
              setState(() => _list.add({
                'id': DateTime.now().millisecondsSinceEpoch,
                'domain_name': ctrl.text,
                'organization': '',
                'source': 'manual',
                'note': '',
              }));
            }
            Navigator.pop(context);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF00E5FF), foregroundColor: Colors.black,
          ),
          child: const Text('Thêm'),
        ),
      ],
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0E1A), elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context)),
        title: const Text('Danh sách trắng', style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(icon: const Icon(Icons.add, color: Color(0xFF00E5FF)), onPressed: _showAddDialog),
        ],
      ),
      body: _list.isEmpty
        ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.playlist_add_check, color: Color(0xFF4A5568), size: 64),
            const SizedBox(height: 16),
            const Text('Chưa có domain nào', style: TextStyle(color: Color(0xFF8892A4), fontSize: 16)),
            const SizedBox(height: 8),
            TextButton(onPressed: _showAddDialog,
              child: const Text('Thêm domain đầu tiên', style: TextStyle(color: Color(0xFF00E5FF)))),
          ]))
        : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _list.length,
            itemBuilder: (_, i) {
              final item = _list[i];
              return Container(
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
                      color: Colors.green.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.check_circle_outline, color: Colors.green, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${item['domain_name']}', style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w600)),
                    if ((item['organization'] as String).isNotEmpty)
                      Text('${item['organization']}',
                        style: const TextStyle(color: Color(0xFF8892A4), fontSize: 12)),
                  ])),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                    onPressed: () => _delete(item['id'] as int),
                  ),
                ]),
              );
            },
          ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddDialog,
        backgroundColor: const Color(0xFF00E5FF),
        foregroundColor: Colors.black,
        icon: const Icon(Icons.add),
        label: const Text('Thêm domain', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }
}
