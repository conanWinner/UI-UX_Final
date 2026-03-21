import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../app/theme/color_schemes.dart';
import '../../../../app/theme/typography.dart';
import '../../../../app/theme/spacing.dart';

/// Google Play required Prominent Disclosure dialog for Accessibility Service.
/// Must be shown BEFORE opening the system accessibility settings.
class AccessibilityDisclosureDialog extends StatelessWidget {
  const AccessibilityDisclosureDialog({super.key});

  /// Show the disclosure and return true if user tapped Allow, false if denied.
  static Future<bool> show(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const AccessibilityDisclosureDialog(),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      contentPadding: EdgeInsets.zero,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
            decoration: BoxDecoration(
              color: AppColors.primary10,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primary70.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.accessibility_new_rounded,
                      size: 36, color: AppColors.primary70),
                ),
                const SizedBox(height: 10),
                Text(
                  'accessibility_disclosure.title'.tr(),
                  style: AppTypography.h4.copyWith(
                    color: AppColors.neutral90,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),

          // Body
          Padding(
            padding: const EdgeInsets.all(AppSpacing.spacing16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'accessibility_disclosure.description'.tr(),
                  style: AppTypography.bodyMedium.copyWith(color: AppColors.neutral70),
                ),
                const SizedBox(height: 16),

                // Data usage list
                _buildUsageItem(
                  Icons.link_rounded,
                  'accessibility_disclosure.usage_links'.tr(),
                ),
                _buildUsageItem(
                  Icons.text_snippet_outlined,
                  'accessibility_disclosure.usage_text'.tr(),
                ),
                _buildUsageItem(
                  Icons.phone_android_rounded,
                  'accessibility_disclosure.usage_apps'.tr(),
                ),

                const SizedBox(height: 16),

                // Privacy assurance
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.success.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.success.withOpacity(0.3)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.lock_outline_rounded,
                          size: 18, color: AppColors.success),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'accessibility_disclosure.privacy_note'.tr(),
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.success,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Actions
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context, false),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      side: BorderSide(color: AppColors.neutral40),
                    ),
                    child: Text(
                      'common.buttons.cancel'.tr(),
                      style: AppTypography.labelLarge
                          .copyWith(color: AppColors.neutral60),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context, true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary70,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    child: Text(
                      'accessibility_disclosure.allow_button'.tr(),
                      style: AppTypography.labelLarge
                          .copyWith(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUsageItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.primary60),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: AppTypography.bodySmall.copyWith(color: AppColors.neutral80),
            ),
          ),
        ],
      ),
    );
  }
}
