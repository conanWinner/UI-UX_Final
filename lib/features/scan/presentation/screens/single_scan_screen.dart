import 'package:flutter/material.dart';
import '../../mock/scan_mock.dart';
import 'scan_result_safe_screen.dart';
import 'scan_result_violation_screen.dart';

class SingleScanScreen extends StatefulWidget {
  const SingleScanScreen({super.key});

  @override
  State<SingleScanScreen> createState() => _SingleScanScreenState();
}

class _SingleScanScreenState extends State<SingleScanScreen> {
  final _ctrl = TextEditingController();
  bool _loading = false;

  void _scan() async {
    if (_ctrl.text.trim().isEmpty) return;
    setState(() => _loading = true);
    await Future.delayed(const Duration(seconds: 2));
    setState(() => _loading = false);
    if (!mounted) return;
    // Mock: fabet = violation, others = safe
    if (_ctrl.text.toLowerCase().contains('fabet') ||
        _ctrl.text.toLowerCase().contains('bet') ||
        _ctrl.text.toLowerCase().contains('casino')) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const ScanResultViolationScreen()));
    } else {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const ScanResultSafeScreen()));
    }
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
        title: const Text('Quét domain', style: TextStyle(color: Colors.white)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF00E5FF).withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF00E5FF).withValues(alpha: 0.2)),
            ),
            child: Row(children: [
              const Icon(Icons.info_outline, color: Color(0xFF00E5FF), size: 18),
              const SizedBox(width: 10),
              const Expanded(child: Text(
                'Nhập domain hoặc URL để kiểm tra mức độ an toàn',
                style: TextStyle(color: Color(0xFF8892A4), fontSize: 13),
              )),
            ]),
          ),
          const SizedBox(height: 24),
          const Text('Domain / URL', style: TextStyle(color: Color(0xFF8892A4), fontSize: 13)),
          const SizedBox(height: 8),
          TextField(
            controller: _ctrl,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.link, color: Color(0xFF8892A4), size: 20),
              suffixIcon: _ctrl.text.isNotEmpty
                ? IconButton(icon: const Icon(Icons.clear, color: Color(0xFF8892A4), size: 18),
                    onPressed: () => setState(() => _ctrl.clear()))
                : null,
              filled: true, fillColor: const Color(0xFF1A2340),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFF2A3550))),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFF2A3550))),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFF00E5FF))),
              hintText: 'example.com hoặc https://example.com',
              hintStyle: const TextStyle(color: Color(0xFF4A5568)),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity, height: 52,
            child: ElevatedButton.icon(
              onPressed: _loading ? null : _scan,
              icon: _loading
                ? const SizedBox(width: 18, height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                : const Icon(Icons.search, size: 20),
              label: Text(_loading ? 'Đang quét...' : 'Quét ngay',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00E5FF), foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(height: 32),
          const Text('Thử với:', style: TextStyle(color: Color(0xFF8892A4), fontSize: 13)),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: [
            _quickChip('google.com'),
            _quickChip('fabet.com'),
            _quickChip('shopee.vn'),
            _quickChip('casino88.net'),
          ]),
          if (_loading) ...[
            const SizedBox(height: 40),
            Center(child: Column(children: [
              const CircularProgressIndicator(color: Color(0xFF00E5FF)),
              const SizedBox(height: 16),
              const Text('Đang phân tích domain...', style: TextStyle(color: Color(0xFF8892A4))),
              const SizedBox(height: 8),
              Text(_ctrl.text, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ])),
          ],
        ]),
      ),
    );
  }

  Widget _quickChip(String domain) {
    return GestureDetector(
      onTap: () => setState(() => _ctrl.text = domain),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFF1A2340),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFF2A3550)),
        ),
        child: Text(domain, style: const TextStyle(color: Color(0xFF8892A4), fontSize: 13)),
      ),
    );
  }
}
