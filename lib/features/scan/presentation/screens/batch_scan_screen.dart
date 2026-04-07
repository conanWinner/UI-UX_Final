import 'package:flutter/material.dart';
import '../../../../app/theme/typography.dart';
import '../../../ui_hub/ui_theme.dart';
import 'batch_processing_screen.dart';

class BatchScanScreen extends StatefulWidget {
  const BatchScanScreen({super.key});
  @override
  State<BatchScanScreen> createState() => _BatchScanScreenState();
}

class _BatchScanScreenState extends State<BatchScanScreen> {
  bool _fileSelected = false;
  bool _loading = false;
  double _progress = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiTheme.bg,
      appBar: UiTheme.appBar(context, 'Quét hàng loạt'),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: UiTheme.primaryLight, borderRadius: BorderRadius.circular(12)),
            child: Row(children: [
              const Icon(Icons.info_outline, color: UiTheme.primary, size: 18),
              const SizedBox(width: 10),
              Expanded(child: Text(
                'Upload file .txt, .csv, .xlsx chứa tối đa 10.000 domain',
                style: AppTypography.bodySmall.copyWith(color: UiTheme.primary),
              )),
            ]),
          ),
          const SizedBox(height: 24),

          // Upload area
          GestureDetector(
            onTap: () => setState(() => _fileSelected = true),
            child: Container(
              width: double.infinity, height: 140,
              decoration: BoxDecoration(
                color: _fileSelected ? UiTheme.primaryLight : UiTheme.bgCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _fileSelected ? UiTheme.primary : UiTheme.border,
                  width: _fileSelected ? 2 : 1,
                  style: _fileSelected ? BorderStyle.solid : BorderStyle.solid,
                ),
              ),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(
                  _fileSelected ? Icons.check_circle_rounded : Icons.upload_file_rounded,
                  color: _fileSelected ? UiTheme.primary : UiTheme.textHint, size: 40,
                ),
                const SizedBox(height: 10),
                Text(
                  _fileSelected ? 'domains_list.csv (1.2 KB)' : 'Nhấn để chọn file',
                  style: AppTypography.bodyMedium.copyWith(
                    color: _fileSelected ? UiTheme.primary : UiTheme.textSecondary,
                    fontWeight: _fileSelected ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
                if (!_fileSelected)
                  Text('.txt, .csv, .xlsx, .xls',
                    style: AppTypography.bodySmall.copyWith(color: UiTheme.textHint)),
              ]),
            ),
          ),
          const SizedBox(height: 20),

          if (_loading) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: UiTheme.cardDecoration,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text('Đang xử lý...', style: AppTypography.labelMedium.copyWith(color: UiTheme.textPrimary)),
                  Text('${(_progress * 100).toInt()}%',
                    style: AppTypography.labelMedium.copyWith(color: UiTheme.primary)),
                ]),
                const SizedBox(height: 10),
                ClipRRect(borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(value: _progress, minHeight: 8,
                    backgroundColor: UiTheme.border,
                    valueColor: AlwaysStoppedAnimation(UiTheme.primary))),
                const SizedBox(height: 8),
                Text('${(_progress * 100).toInt()} / 100 domain đã xử lý',
                  style: AppTypography.bodySmall.copyWith(color: UiTheme.textSecondary)),
              ]),
            ),
            const SizedBox(height: 16),
          ],

          const Spacer(),
          SizedBox(
            width: double.infinity, height: 52,
            child: ElevatedButton.icon(
              onPressed: (!_fileSelected || _loading) ? null : () async {
                setState(() => _loading = true);
                for (int i = 1; i <= 10; i++) {
                  await Future.delayed(const Duration(milliseconds: 200));
                  setState(() => _progress = i / 10);
                }
                setState(() => _loading = false);
                if (mounted) Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const BatchProcessingScreen()));
              },
              icon: _loading
                ? const SizedBox(width: 18, height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.batch_prediction_rounded, size: 20),
              label: Text(_loading ? 'Đang xử lý...' : 'Bắt đầu quét hàng loạt'),
              style: UiTheme.primaryBtn,
            ),
          ),
        ]),
      ),
    );
  }
}
