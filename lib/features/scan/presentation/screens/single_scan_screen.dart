import 'package:flutter/material.dart';
import '../../../../app/theme/color_schemes.dart';
import '../../../../app/theme/typography.dart';
import '../../../ui_hub/ui_theme.dart';
import 'scan_result_safe_screen.dart';
import 'scan_result_violation_screen.dart';
import 'scan_result_warning_screen.dart';
import 'scan_result_fake_screen.dart';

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
    final domain = _ctrl.text.toLowerCase();
    if (domain.contains('fake') || domain.contains('gia-mao') || domain.contains('vietcombank-fake')) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const ScanResultFakeScreen()));
    } else if (domain.contains('vnexpress-fake') || domain.contains('bao-gia') || domain.contains('news-fake')) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const ScanResultWarningScreen()));
    } else if (domain.contains('fabet') || domain.contains('bet') || domain.contains('casino')) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const ScanResultViolationScreen()));
    } else {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const ScanResultSafeScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: UiTheme.appBar(context, 'Quét domain'),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: UiTheme.primaryLight, borderRadius: BorderRadius.circular(12),
            ),
            child: Row(children: [
              const Icon(Icons.info_outline, color: UiTheme.primary, size: 18),
              const SizedBox(width: 10),
              Expanded(child: Text(
                'Nhập domain hoặc URL để kiểm tra mức độ an toàn',
                style: AppTypography.bodySmall.copyWith(color: UiTheme.primary),
              )),
            ]),
          ),
          const SizedBox(height: 24),

          Text('Domain / URL', style: AppTypography.labelMedium.copyWith(color: UiTheme.textSecondary)),
          const SizedBox(height: 8),
          TextField(
            controller: _ctrl,
            style: AppTypography.bodyMedium.copyWith(color: UiTheme.textPrimary),
            onChanged: (_) => setState(() {}),
            decoration: UiTheme.inputDecoration(
              'example.com hoặc https://example.com',
              prefix: Icons.link_rounded,
            ).copyWith(
              suffixIcon: _ctrl.text.isNotEmpty
                ? IconButton(icon: Icon(Icons.clear, color: UiTheme.textSecondary, size: 18),
                    onPressed: () => setState(() => _ctrl.clear()))
                : null,
            ),
          ),
          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity, height: 52,
            child: ElevatedButton.icon(
              onPressed: _loading ? null : _scan,
              icon: _loading
                ? const SizedBox(width: 18, height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.search_rounded, size: 20),
              label: Text(_loading ? 'Đang quét...' : 'Quét ngay'),
              style: UiTheme.primaryBtn,
            ),
          ),
          const SizedBox(height: 28),

          Text('Thử với:', style: AppTypography.labelMedium.copyWith(color: UiTheme.textSecondary)),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: [
            _chip('google.com'),
            _chip('fabet.com'),
            _chip('vietcombank-fake.net'),
            _chip('vnexpress-fake.com'),
          ]),

          if (_loading) ...[
            const SizedBox(height: 40),
            Center(child: Column(children: [
              CircularProgressIndicator(color: UiTheme.primary),
              const SizedBox(height: 16),
              Text('Đang phân tích domain...',
                style: AppTypography.bodyMedium.copyWith(color: UiTheme.textSecondary)),
              const SizedBox(height: 6),
              Text(_ctrl.text, style: AppTypography.labelLarge.copyWith(color: UiTheme.textPrimary)),
            ])),
          ],
        ]),
      ),
    );
  }

  Widget _chip(String domain) {
    return GestureDetector(
      onTap: () => setState(() => _ctrl.text = domain),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: UiTheme.bgCard, borderRadius: BorderRadius.circular(20),
          border: Border.all(color: UiTheme.border),
        ),
        child: Text(domain, style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary)),
      ),
    );
  }
}
