import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../app/theme/typography.dart';
import '../../../../app/theme/color_schemes.dart';
import '../../../../app/theme/spacing.dart';
import '../../data/services/security_analyzer.dart';
import '../../../home/data/models/text_scan_result.dart';

class BubbleScanWarningDialog extends StatelessWidget {
  final List<ThreatInfo> urlThreats;
  final TextScanResult? textResult;

  const BubbleScanWarningDialog({
    super.key,
    required this.urlThreats,
    this.textResult,
  });

  static Future<void> show(
    BuildContext context, {
    required List<ThreatInfo> urlThreats,
    TextScanResult? textResult,
  }) {
    return showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 300),
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutBack);
        return ScaleTransition(scale: curved, child: FadeTransition(opacity: animation, child: child));
      },
      pageBuilder: (context, animation, secondaryAnimation) {
        return BubbleScanWarningDialog(urlThreats: urlThreats, textResult: textResult);
      },
    );
  }

  bool get _hasDangerousUrl => urlThreats.any((t) => t.isDangerous);
  bool get _hasWarningUrl => urlThreats.any((t) => t.isWarning);
  bool get _isTextDangerous => textResult != null && !textResult!.isSafe;
  bool get _isDangerous => _hasDangerousUrl || _isTextDangerous;
  bool get _isWarning => !_isDangerous && _hasWarningUrl;

  @override
  Widget build(BuildContext context) {
    Color accentColor;
    Gradient headerGradient;
    IconData headerIcon;
    String headerTitle;
    String headerBadge;

    if (_isDangerous) {
      accentColor = AppColors.danger;
      headerGradient = const LinearGradient(
        begin: Alignment.topLeft, end: Alignment.bottomRight,
        colors: [Color(0xFFCC2929), Color(0xFFFF5252)],
      );
      headerIcon = Icons.gpp_bad_rounded;
      headerTitle = 'bubble_scan.title_link'.tr();
      headerBadge = '⚠ ${'common.status.dangerous'.tr()}';
    } else if (_isWarning) {
      accentColor = AppColors.attention;
      headerGradient = const LinearGradient(
        begin: Alignment.topLeft, end: Alignment.bottomRight,
        colors: [Color(0xFFE07B00), Color(0xFFFFAA33)],
      );
      headerIcon = Icons.gpp_maybe_rounded;
      headerTitle = 'bubble_scan.title_warning'.tr();
      headerBadge = '⚡ ${'common.status.warning'.tr()}';
    } else {
      accentColor = AppColors.success;
      headerGradient = const LinearGradient(
        begin: Alignment.topLeft, end: Alignment.bottomRight,
        colors: [Color(0xFF1A8A4A), Color(0xFF34C77B)],
      );
      headerIcon = Icons.verified_user_rounded;
      headerTitle = 'bubble_scan.title_text'.tr();
      headerBadge = '✓ ${'common.status.safe'.tr()}';
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Material(
          color: Colors.transparent,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400, maxHeight: 600),
            decoration: BoxDecoration(
              color: AppColors.neutral0,
              borderRadius: BorderRadius.circular(AppRadius.radiusXXLarge),
              boxShadow: [
                BoxShadow(color: accentColor.withValues(alpha: 0.3), blurRadius: 40, offset: const Offset(0, 12)),
                BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 20, offset: const Offset(0, 4)),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildHeader(headerGradient, headerIcon, headerTitle, headerBadge),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                    child: Column(
                      children: [
                        if (textResult != null) _buildTextSection(textResult!),
                        if (textResult != null && urlThreats.isNotEmpty) const SizedBox(height: 12),
                        if (urlThreats.isNotEmpty) _buildUrlSection(),
                        if (textResult == null && urlThreats.isEmpty) _buildNoDataSection(),
                      ],
                    ),
                  ),
                ),
                _buildCloseButton(context, accentColor),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(Gradient gradient, IconData icon, String title, String badge) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 20),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(AppRadius.radiusXXLarge),
          topRight: Radius.circular(AppRadius.radiusXXLarge),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 52, height: 52,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 1.5),
            ),
            child: Icon(icon, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.h3.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
                const SizedBox(height: 5),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(AppRadius.radiusFull),
                  ),
                  child: Text(badge, style: AppTypography.labelSmall.copyWith(color: Colors.white, fontWeight: FontWeight.w700, letterSpacing: 1.0)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextSection(TextScanResult result) {
    final isSafe = result.isSafe;
    final color = isSafe ? AppColors.success : AppColors.danger;
    final bgColor = isSafe ? AppColors.success10 : AppColors.danger10;
    return _buildCard(
      color: color, bgColor: bgColor,
      icon: Icons.text_snippet_rounded,
      sectionLabel: 'bubble_scan.section_text'.tr(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(isSafe ? Icons.check_circle_rounded : Icons.report_rounded, color: color, size: 20),
              const SizedBox(width: 8),
              Text(isSafe ? 'bubble_scan.text_safe'.tr() : 'bubble_scan.text_dangerous'.tr(),
                  style: AppTypography.labelLarge.copyWith(color: color, fontWeight: FontWeight.w700)),
              const Spacer(),
              _buildBadge('${isSafe ? 90 : 95}%', color),
            ],
          ),
          if (result.apiType != null) ...[
            const SizedBox(height: 8),
            _buildInfoRow(Icons.category_outlined, 'bubble_scan.type_label'.tr(namedArgs: {'type': ''}), _getTextTypeLabel(result.apiType!)),
          ],
          if (result.model != null && result.model!.isNotEmpty) ...[
            const SizedBox(height: 4),
            _buildInfoRow(Icons.memory_rounded, 'Model', result.model!),
          ],
        ],
      ),
    );
  }

  Widget _buildUrlSection() {
    final hasDangerous = urlThreats.any((t) => t.isDangerous);
    final hasWarning = urlThreats.any((t) => t.isWarning);
    Color color;
    Color bgColor;
    String sectionStatus;
    if (hasDangerous) {
      color = AppColors.danger; bgColor = AppColors.danger10;
      sectionStatus = '${urlThreats.where((t) => t.isDangerous).length} ${'bubble_scan.url_dangerous'.tr()}';
    } else if (hasWarning) {
      color = AppColors.attention; bgColor = AppColors.attention10;
      sectionStatus = '${urlThreats.where((t) => t.isWarning).length} ${'bubble_scan.url_warning'.tr()}';
    } else {
      color = AppColors.success; bgColor = AppColors.success10;
      sectionStatus = 'bubble_scan.url_safe'.tr();
    }
    return _buildCard(
      color: color, bgColor: bgColor,
      icon: Icons.link_rounded,
      sectionLabel: 'bubble_scan.section_url'.tr() + ' (${urlThreats.length})',
      child: Column(
        children: [
          Row(
            children: [
              Icon(hasDangerous ? Icons.report_rounded : hasWarning ? Icons.info_rounded : Icons.check_circle_rounded, color: color, size: 20),
              const SizedBox(width: 8),
              Expanded(child: Text(sectionStatus, style: AppTypography.labelLarge.copyWith(color: color, fontWeight: FontWeight.w700))),
            ],
          ),
          const SizedBox(height: 10),
          ...urlThreats.map((t) => _buildUrlRow(t)),
        ],
      ),
    );
  }

  Widget _buildUrlRow(ThreatInfo threat) {
    final color = threat.isDangerous ? AppColors.danger : threat.isWarning ? AppColors.attention : AppColors.success;
    final icon = threat.isDangerous ? Icons.dangerous_rounded : threat.isWarning ? Icons.warning_amber_rounded : Icons.check_circle_outline_rounded;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(AppRadius.radiusSmall),
        border: Border.all(color: color.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 16),
              const SizedBox(width: 6),
              Expanded(
                child: Text(threat.url,
                    style: AppTypography.bodySmall.copyWith(color: AppColors.neutral80, fontFamily: 'monospace', fontSize: 11),
                    maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
              const SizedBox(width: 6),
              _buildBadge('${(threat.confidence * 100).toInt()}%', color),
            ],
          ),
          if (threat.typeDomain != null && threat.typeDomain!.isNotEmpty) ...[
            const SizedBox(height: 4),
            _buildInfoRow(Icons.label_outline_rounded, 'Loại', threat.typeDomain!),
          ],
          if (threat.apiResult != null) ...[
            const SizedBox(height: 2),
            _buildInfoRow(Icons.code_rounded, 'Mã', _getUrlResultLabel(threat.apiResult!)),
          ],
          if (threat.notes.isNotEmpty) ...[
            const SizedBox(height: 4),
            ...threat.notes.take(2).map((note) => Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.notes_rounded, size: 12, color: AppColors.neutral50),
                  const SizedBox(width: 4),
                  Expanded(child: Text(note, style: AppTypography.bodySmall.copyWith(color: AppColors.neutral60, fontSize: 11))),
                ],
              ),
            )),
          ],
        ],
      ),
    );
  }

  Widget _buildNoDataSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.neutral10, borderRadius: BorderRadius.circular(AppRadius.radiusLarge)),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, color: AppColors.neutral50, size: 20),
          const SizedBox(width: 10),
          Text('bubble_scan.no_content'.tr(), style: AppTypography.bodyMedium.copyWith(color: AppColors.neutral60)),
        ],
      ),
    );
  }

  Widget _buildCard({required Color color, required Color bgColor, required IconData icon, required String sectionLabel, required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppRadius.radiusLarge),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(6)),
                  child: Icon(icon, color: color, size: 14),
                ),
                const SizedBox(width: 8),
                Text(sectionLabel, style: AppTypography.labelSmall.copyWith(color: AppColors.neutral60, letterSpacing: 0.3, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          Padding(padding: const EdgeInsets.fromLTRB(14, 10, 14, 14), child: child),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 12, color: AppColors.neutral50),
        const SizedBox(width: 4),
        Text('$label: ', style: AppTypography.labelSmall.copyWith(color: AppColors.neutral50)),
        Expanded(child: Text(value, style: AppTypography.labelSmall.copyWith(color: AppColors.neutral70), overflow: TextOverflow.ellipsis)),
      ],
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.radiusFull),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(text, style: AppTypography.labelSmall.copyWith(color: color, fontWeight: FontWeight.w700, fontSize: 10)),
    );
  }

  Widget _buildCloseButton(BuildContext context, Color accentColor) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: SizedBox(
        width: double.infinity, height: 46,
        child: ElevatedButton(
          onPressed: () => Navigator.of(context).pop(),
          style: ElevatedButton.styleFrom(
            backgroundColor: accentColor, foregroundColor: Colors.white, elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.radiusMedium)),
          ),
          child: Text('bubble_scan.close'.tr(), style: AppTypography.labelLarge.copyWith(color: Colors.white, letterSpacing: 0.5)),
        ),
      ),
    );
  }

  String _getTextTypeLabel(int type) {
    switch (type) {
      case 0: return 'text_scan.type_0'.tr();
      case 1: return 'text_scan.type_1'.tr();
      case 2: return 'text_scan.type_2'.tr();
      case 3: return 'text_scan.type_3'.tr();
      case 4: return 'text_scan.type_4'.tr();
      case 5: return 'text_scan.type_5'.tr();
      default: return 'text_scan.type_other'.tr(namedArgs: {'type': '$type'});
    }
  }

  String _getUrlResultLabel(int result) {
    switch (result) {
      case 0: return 'url_scan.result_0'.tr();
      case 1: return 'url_scan.result_1'.tr();
      case 21: return 'url_scan.result_21'.tr();
      default: return 'url_scan.result_other'.tr(namedArgs: {'code': '$result'});
    }
  }
}
