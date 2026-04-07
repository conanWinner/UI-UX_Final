import 'package:flutter/material.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});
  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _currentCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _loading = false;
  bool _success = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0E1A), elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context)),
        title: const Text('Đổi mật khẩu', style: TextStyle(color: Colors.white)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: _success ? _buildSuccess() : _buildForm(),
      ),
    );
  }

  Widget _buildForm() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _passField('Mật khẩu hiện tại', _currentCtrl),
      const SizedBox(height: 16),
      _passField('Mật khẩu mới', _newCtrl),
      const SizedBox(height: 16),
      _passField('Xác nhận mật khẩu mới', _confirmCtrl),
      const Spacer(),
      SizedBox(
        width: double.infinity, height: 52,
        child: ElevatedButton(
          onPressed: _loading ? null : () async {
            setState(() => _loading = true);
            await Future.delayed(const Duration(seconds: 1));
            setState(() { _loading = false; _success = true; });
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF00E5FF), foregroundColor: Colors.black,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: _loading
            ? const SizedBox(width: 20, height: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
            : const Text('Cập nhật mật khẩu', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ),
      ),
    ]);
  }

  Widget _buildSuccess() {
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(
        width: 80, height: 80,
        decoration: BoxDecoration(color: Colors.green.withValues(alpha: 0.1), shape: BoxShape.circle),
        child: const Icon(Icons.check_circle, color: Colors.green, size: 44),
      ),
      const SizedBox(height: 20),
      const Text('Đổi mật khẩu thành công!', style: TextStyle(
        color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold,
      )),
      const SizedBox(height: 8),
      const Text('Mật khẩu của bạn đã được cập nhật.',
        style: TextStyle(color: Color(0xFF8892A4))),
      const SizedBox(height: 32),
      SizedBox(
        width: double.infinity, height: 52,
        child: ElevatedButton(
          onPressed: () => Navigator.pop(context),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF00E5FF), foregroundColor: Colors.black,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: const Text('Xong', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ),
      ),
    ]));
  }

  Widget _passField(String label, TextEditingController ctrl) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(color: Color(0xFF8892A4), fontSize: 13)),
      const SizedBox(height: 8),
      TextField(
        controller: ctrl, obscureText: true,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFF8892A4), size: 20),
          filled: true, fillColor: const Color(0xFF1A2340),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF2A3550))),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF2A3550))),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF00E5FF))),
        ),
      ),
    ]);
  }
}
