import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../app/theme/typography.dart';
import '../screens/dangerous_links_history_screen.dart';

/// Dialog cảnh báo khi click vào link nguy hiểm
class DangerousLinkWarningDialog extends StatelessWidget {
  final DangerousLinkRecord linkRecord;

  const DangerousLinkWarningDialog({
    super.key,
    required this.linkRecord,
  });

  static Future<void> show(BuildContext context, DangerousLinkRecord linkRecord) {
    return showDialog(
      context: context,
      builder: (context) => DangerousLinkWarningDialog(linkRecord: linkRecord),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDangerous = linkRecord.riskLevel == 'dangerous';
    final color = isDangerous ? Colors.red : Colors.orange;
    final icon = isDangerous ? Icons.dangerous : Icons.warning;
    final title = isDangerous ? '⚠️ Link Nguy Hiểm' : '⚠️ Link Cần Thận Trọng';

    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      contentPadding: EdgeInsets.zero,
      content: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Colors.white,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header với icon cảnh báo
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon,
                      color: color.withValues(alpha: 0.8),
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    style: AppTypography.h4.copyWith(
                      color: color.withValues(alpha: 0.9),
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            // Nội dung cảnh báo
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // URL
                  _buildInfoSection(
                    'Link:',
                    linkRecord.url,
                    Icons.link,
                    color,
                    isUrl: true,
                  ),

                  if (linkRecord.reason.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _buildInfoSection(
                      'Lý do:',
                      linkRecord.reason,
                      Icons.info_outline,
                      color,
                    ),
                  ],

                  if (linkRecord.context.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _buildInfoSection(
                      'Ngữ cảnh:',
                      linkRecord.context,
                      Icons.description_outlined,
                      color,
                    ),
                  ],

                  const SizedBox(height: 16),
                  _buildInfoSection(
                    'Phát hiện lúc:',
                    linkRecord.detectedAt,
                    Icons.access_time,
                    color,
                  ),

                  const SizedBox(height: 20),

                  // Khuyến nghị
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.blue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.lightbulb_outline, 
                                 color: Colors.blue.withValues(alpha: 0.8), size: 20),
                            const SizedBox(width: 8),
                            Text(
                              'Khuyến nghị:',
                              style: AppTypography.bodyMedium.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.blue.withValues(alpha: 0.9),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          isDangerous
                              ? '• Không truy cập link này\n• Có thể chứa mã độc hoặc lừa đảo\n• Báo cáo nếu nhận được từ nguồn đáng tin'
                              : '• Thận trọng khi truy cập\n• Kiểm tra kỹ trước khi nhập thông tin\n• Sử dụng VPN nếu cần thiết',
                          style: AppTypography.bodySmall.copyWith(
                            color: Colors.blue.withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Action buttons
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _copyUrl(context),
                      icon: const Icon(Icons.copy, size: 18),
                      label: const Text('Sao chép'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.grey.withValues(alpha: 0.8),
                        side: BorderSide(color: Colors.grey.withValues(alpha: 0.4)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close, size: 18),
                      label: const Text('Đóng'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: color,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  if (!isDangerous) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _openUrlWithWarning(context),
                        icon: const Icon(Icons.open_in_browser, size: 18),
                        label: const Text('Mở'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoSection(
    String label,
    String value,
    IconData icon,
    Color color, {
    bool isUrl = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color.withValues(alpha: 0.8), size: 16),
            const SizedBox(width: 8),
            Text(
              label,
              style: AppTypography.bodySmall.copyWith(
                fontWeight: FontWeight.bold,
                color: color.withValues(alpha: 0.9),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
          ),
          child: Text(
            value,
            style: AppTypography.bodySmall.copyWith(
              color: Colors.grey.withValues(alpha: 0.9),
              fontFamily: isUrl ? 'monospace' : null,
            ),
          ),
        ),
      ],
    );
  }

  void _copyUrl(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: linkRecord.url));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã sao chép URL'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _openUrlWithWarning(BuildContext context) async {
    // Chỉ cho phép mở link warning, không phải dangerous
    if (linkRecord.riskLevel == 'dangerous') return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('⚠️ Xác nhận mở link'),
        content: const Text(
          'Bạn có chắc muốn mở link này? '
          'Link này đã được đánh dấu là cần thận trọng.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.orange),
            child: const Text('Mở link'),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      try {
        final uri = Uri.parse(linkRecord.url.startsWith('http') 
            ? linkRecord.url 
            : 'https://${linkRecord.url}');
        
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
          Navigator.of(context).pop(); // Đóng dialog chính
        } else {
          throw 'Không thể mở URL';
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Lỗi mở link: $e')),
          );
        }
      }
    }
  }
}