// lib/app/theme/app_theme.dart
// Purpose: Central place for ThemeData, color schemes, and text styles.
// How to use: Import and use AppTheme.theme in MaterialApp.

import 'package:flutter/material.dart';
import 'color_schemes.dart';
import 'typography.dart';
import 'spacing.dart';

class AppTheme {
  static ThemeData get theme => ThemeData(
        // Use teal #00BFA5 as the seed color for the color scheme
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary60,
          onPrimary: AppColors.neutral0,
          primaryContainer: AppColors.primary10,
          onPrimaryContainer: AppColors.primary90,
          secondary: AppColors.secondary,
          onSecondary: AppColors.neutral0,
          error: AppColors.danger,
          onError: AppColors.neutral0,
          surface: AppColors.neutral0,
          onSurface: AppColors.neutral90,
          surfaceContainerHighest: AppColors.neutral20,
          outline: AppColors.neutral40,
        ),
        
        // Set default text theme using typography system
        textTheme: TextTheme(
          // Display styles
          displayLarge: AppTypography.display1.copyWith(color: AppColors.neutral90),
          displayMedium: AppTypography.display2.copyWith(color: AppColors.neutral90),
          
          // Heading styles
          headlineLarge: AppTypography.h1.copyWith(color: AppColors.neutral90),
          headlineMedium: AppTypography.h2.copyWith(color: AppColors.neutral90),
          headlineSmall: AppTypography.h3.copyWith(color: AppColors.neutral90),
          titleLarge: AppTypography.h4.copyWith(color: AppColors.neutral90),
          
          // Body styles
          bodyLarge: AppTypography.bodyLarge.copyWith(color: AppColors.neutral70),
          bodyMedium: AppTypography.bodyMedium.copyWith(color: AppColors.neutral70),
          bodySmall: AppTypography.bodySmall.copyWith(color: AppColors.neutral60),
          
          // Label styles
          labelLarge: AppTypography.labelLarge.copyWith(color: AppColors.neutral80),
          labelMedium: AppTypography.labelMedium.copyWith(color: AppColors.neutral80),
          labelSmall: AppTypography.labelSmall.copyWith(color: AppColors.neutral70),
        ),
        
        // Use Material 3 design
        useMaterial3: true,
        
        // Set app bar theme
        appBarTheme: AppBarTheme(
          backgroundColor: AppColors.neutral0,
          foregroundColor: AppColors.neutral90,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: AppTypography.h2.copyWith(color: AppColors.neutral90),
        ),
        
        // Set card theme
        cardTheme: CardThemeData(
          color: AppColors.neutral0,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.radiusLarge),
            side: BorderSide(color: AppColors.neutral30, width: 1),
          ),
        ),
        
        // Set elevated button theme
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary60,
            foregroundColor: AppColors.neutral0,
            elevation: 0,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.spacing24,
              vertical: AppSpacing.spacing16,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.radiusMedium),
            ),
            textStyle: AppTypography.labelLarge,
          ),
        ),
        
        // Set outlined button theme
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primary60,
            side: BorderSide(color: AppColors.primary60, width: 2),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.spacing24,
              vertical: AppSpacing.spacing16,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.radiusMedium),
            ),
            textStyle: AppTypography.labelLarge,
          ),
        ),
        
        // Set text button theme
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: AppColors.primary60,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.spacing16,
              vertical: AppSpacing.spacing12,
            ),
            textStyle: AppTypography.labelLarge,
          ),
        ),
        
        // Set input decoration theme
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.neutral10,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.radiusMedium),
            borderSide: BorderSide(color: AppColors.neutral40),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.radiusMedium),
            borderSide: BorderSide(color: AppColors.neutral40),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.radiusMedium),
            borderSide: BorderSide(color: AppColors.primary60, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.radiusMedium),
            borderSide: BorderSide(color: AppColors.danger),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.spacing16,
            vertical: AppSpacing.spacing16,
          ),
          hintStyle: AppTypography.bodyMedium.copyWith(color: AppColors.neutral50),
        ),
        
        // Set scaffold background color
        scaffoldBackgroundColor: AppColors.neutral10,
      );
}
