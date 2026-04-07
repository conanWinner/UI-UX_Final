/// Shared design tokens cho các màn UI mockup
/// Đồng bộ với AppColors và AppTheme của app chính
import 'package:flutter/material.dart';
import '../../app/theme/color_schemes.dart';
import '../../app/theme/typography.dart';
import '../../app/theme/spacing.dart';

class UiTheme {
  // Backgrounds
  static const Color bg = Color(0xFFF5F7FA);
  static const Color bgCard = Colors.white;
  static const Color bgInput = Color(0xFFFAFAFA);

  // Primary — teal từ AppColors
  static const Color primary = AppColors.primary60;    // #00BFA5
  static const Color primaryDark = AppColors.primary80; // #00917C
  static const Color primaryLight = AppColors.primary10; // #E0F7F4

  // Text
  static const Color textPrimary = AppColors.neutral90;   // #424242
  static const Color textSecondary = AppColors.neutral60; // #9E9E9E
  static const Color textHint = AppColors.neutral50;      // #BDBDBD

  // Border
  static const Color border = AppColors.neutral30;  // #EEEEEE
  static const Color borderFocus = AppColors.primary60;

  // Status
  static const Color success = AppColors.success;   // #40C58B
  static const Color danger = AppColors.danger;     // #E14747
  static const Color warning = AppColors.warning;   // #F9BB00
  static const Color info = AppColors.info;         // #2A88F4

  // Card shadow
  static List<BoxShadow> get cardShadow => [
    BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, 4)),
  ];

  // Input decoration
  static InputDecoration inputDecoration(String hint, {IconData? prefix}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: AppTypography.bodyMedium.copyWith(color: textHint),
      prefixIcon: prefix != null ? Icon(prefix, color: textSecondary, size: 20) : null,
      filled: true,
      fillColor: bgInput,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: borderFocus, width: 2),
      ),
    );
  }

  // Primary button style
  static ButtonStyle get primaryBtn => ElevatedButton.styleFrom(
    backgroundColor: primary,
    foregroundColor: Colors.white,
    elevation: 0,
    minimumSize: const Size(double.infinity, 52),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    textStyle: AppTypography.labelLarge,
  );

  // Outlined button style
  static ButtonStyle get outlinedBtn => OutlinedButton.styleFrom(
    foregroundColor: primary,
    side: const BorderSide(color: primary),
    minimumSize: const Size(double.infinity, 52),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    textStyle: AppTypography.labelLarge,
  );

  // Card decoration
  static BoxDecoration get cardDecoration => BoxDecoration(
    color: bgCard,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: border),
    boxShadow: cardShadow,
  );

  // Section card (no shadow, just border)
  static BoxDecoration get sectionDecoration => BoxDecoration(
    color: bgCard,
    borderRadius: BorderRadius.circular(12),
    border: Border.all(color: border),
  );

  // Status badge
  static Widget badge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label, style: AppTypography.labelSmall.copyWith(
        color: color, fontWeight: FontWeight.bold,
      )),
    );
  }

  // AppBar
  static AppBar appBar(BuildContext context, String title, {List<Widget>? actions}) {
    return AppBar(
      backgroundColor: bgCard,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios, color: AppColors.neutral90, size: 20),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text(title, style: AppTypography.h3.copyWith(color: textPrimary)),
      actions: actions,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: border),
      ),
    );
  }
}
