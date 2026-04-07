import 'package:flutter/material.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _firstNameCtrl = TextEditingController(text: 'Demo');
  final _lastNameCtrl = TextEditingController(text: 'Nguyễn Văn');
  final _emailCtrl = TextEditingController(text: 'demo@shieldnet.vn');
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0E1A), elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context)),
        title: const Text('Chỉnh sửa thông tin', style: TextStyle(color: Colors.white)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          Center(child: Stack(children: [
            Container(
              width: 80, height: 80,
              decoration: const BoxDecoration(
                gradient: LinearGradient(colors: [Color(0xFF00E5FF), Color(0xFF0070FF)]),
                shape: BoxShape.circle,
              ),
              child: const Center(child: Text('ND',
                style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold))),
            ),
            Positioned(bottom: 0, right: 0, child: Container(
              width: 26, height: 26,
              decoration: const BoxDecoration(color: Color(0xFF00E5FF), shape: BoxShape.circle),
              child: const Icon(Icons.camera_alt, color: Colors.black, size: 14),
            )),
          ])),
          const SizedBox(height: 32),
          _field('Họ', _lastNameCtrl),
          const SizedBox(height: 16),
          _field('Tên', _firstNameCtrl),
          const SizedBox(height: 16),
          _field('Email', _emailCtrl, enabled: false),
          const Spacer(),
          SizedBox(
            width: double.infinity, height: 52,
            child: ElevatedButton(
              onPressed: _loading ? null : () async {
                setState(() => _loading = true);
                await Future.delayed(const Duration(seconds: 1));
                if (mounted) { Navigator.pop(context); }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00E5FF), foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: _loading
                ? const SizedBox(width: 20, height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                : const Text('Lưu thay đổi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl, {bool enabled = true}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(color: Color(0xFF8892A4), fontSize: 13)),
      const SizedBox(height: 8),
      TextField(
        controller: ctrl, enabled: enabled,
        style: TextStyle(color: enabled ? Colors.white : const Color(0xFF4A5568)),
        decoration: InputDecoration(
          filled: true, fillColor: const Color(0xFF1A2340),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF2A3550))),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF2A3550))),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF00E5FF))),
          disabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF1A2340))),
        ),
      ),
    ]);
  }
}
