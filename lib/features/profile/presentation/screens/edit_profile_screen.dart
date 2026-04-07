import 'package:flutter/material.dart';
import '../../../../app/theme/color_schemes.dart';
import '../../../../app/theme/typography.dart';
import '../../../ui_hub/ui_theme.dart';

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
      backgroundColor: UiTheme.bg,
      appBar: UiTheme.appBar(context, 'Chỉnh sửa thông tin'),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          // Avatar
          Center(child: Stack(children: [
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(
                gradient: AppGradients.gradientPrimaryLinear, shape: BoxShape.circle,
              ),
              child: Center(child: Text('ND',
                style: AppTypography.h2.copyWith(color: Colors.white))),
            ),
            Positioned(bottom: 0, right: 0, child: Container(
              width: 26, height: 26,
              decoration: const BoxDecoration(color: UiTheme.primary, shape: BoxShape.circle),
              child: const Icon(Icons.camera_alt, color: Colors.white, size: 14),
            )),
          ])),
          const SizedBox(height: 28),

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
                if (mounted) Navigator.pop(context);
              },
              style: UiTheme.primaryBtn,
              child: _loading
                ? const SizedBox(width: 20, height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Text('Lưu thay đổi'),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl, {bool enabled = true}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: AppTypography.labelMedium.copyWith(color: UiTheme.textSecondary)),
      const SizedBox(height: 8),
      TextField(
        controller: ctrl, enabled: enabled,
        style: AppTypography.bodyMedium.copyWith(
          color: enabled ? UiTheme.textPrimary : UiTheme.textHint),
        decoration: UiTheme.inputDecoration('Nhập $label').copyWith(
          disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: UiTheme.border),
          ),
          fillColor: enabled ? UiTheme.bgInput : UiTheme.bg,
        ),
      ),
    ]);
  }
}
