import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../../app/theme/color_schemes.dart';
import '../../../../app/theme/typography.dart';
import '../../../../app/theme/spacing.dart';
import '../../../../core/services/localization_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text('settings.title'.tr()),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.neutral90),
          onPressed: () => Navigator.of(context).pop(),
        ),
        titleTextStyle: AppTypography.h3.copyWith(
          color: AppColors.neutral90,
          fontWeight: FontWeight.w600,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.spacing24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Language Section
            _buildSectionCard(
              title: 'settings.language.title'.tr(),
              children: [
                _buildLanguageSelector(),
              ],
            ),
            
            const SizedBox(height: AppSpacing.spacing24),
            
            // General Section
            _buildSectionCard(
              title: 'settings.general.title'.tr(),
              children: [
                _buildSettingsTile(
                  icon: Icons.notifications_outlined,
                  title: 'settings.general.notifications'.tr(),
                  subtitle: 'settings.general.notificationsDesc'.tr(),
                  onTap: () {
                    // TODO: Navigate to notifications settings
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('home.developing'.tr())),
                    );
                  },
                ),
                _buildDivider(),
                _buildSettingsTile(
                  icon: Icons.privacy_tip_outlined,
                  title: 'settings.general.privacy'.tr(),
                  subtitle: 'settings.general.privacyDesc'.tr(),
                  onTap: () {
                    // TODO: Navigate to privacy settings
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('home.developing'.tr())),
                    );
                  },
                ),
                _buildDivider(),
                _buildSettingsTile(
                  icon: Icons.info_outline,
                  title: 'settings.general.about'.tr(),
                  subtitle: 'settings.general.aboutDesc'.tr(),
                  onTap: () {
                    // TODO: Navigate to about screen
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('home.developing'.tr())),
                    );
                  },
                ),
              ],
            ),
            
            const SizedBox(height: AppSpacing.spacing24),
            
            // Advanced Section
            _buildSectionCard(
              title: 'settings.advanced.title'.tr(),
              children: [
                
                _buildSettingsTile(
                  icon: Icons.security_outlined,
                  title: 'settings.advanced.permissions'.tr(),
                  subtitle: 'settings.advanced.permissionsDesc'.tr(),
                  onTap: () {
                    // TODO: Navigate to permissions settings
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('home.developing'.tr())),
                    );
                  },
                ),
                _buildDivider(),
                _buildSettingsTile(
                  icon: Icons.refresh_outlined,
                  title: 'settings.advanced.reset'.tr(),
                  subtitle: 'settings.advanced.resetDesc'.tr(),
                  onTap: () {
                    // TODO: Show reset confirmation dialog
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('home.developing'.tr())),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Text(
              title,
              style: AppTypography.h4.copyWith(
                color: AppColors.neutral90,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ...children,
        ],
      ),
    );
  }

  Widget _buildLanguageSelector() {
    // Get current locale from EasyLocalization
    final currentLocale = context.locale;
    final supportedLanguages = LocalizationService.getSupportedLocales();
    
    return Column(
      children: [
        // Current Language Display
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary60.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.language,
                  color: AppColors.primary60,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'settings.language.currentLanguage'.tr(),
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.neutral60,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      LocalizationService.getLanguageName(currentLocale.languageCode),
                      style: AppTypography.bodyLarge.copyWith(
                        color: AppColors.neutral90,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 16),
        _buildDivider(),
        
        // Language Options
        for (final locale in supportedLanguages) ...[
          () {
            final isSelected = currentLocale.languageCode == locale.languageCode;
            final isLast = locale == supportedLanguages.last;
            
            return Column(
              children: [
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _changeLanguage(context, locale.languageCode),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected ? AppColors.primary60 : AppColors.neutral40,
                                width: 2,
                              ),
                              color: isSelected ? AppColors.primary60 : Colors.transparent,
                            ),
                            child: isSelected
                                ? const Icon(
                                    Icons.check,
                                    size: 12,
                                    color: Colors.white,
                                  )
                                : null,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  LocalizationService.getNativeLanguageName(locale.languageCode),
                                  style: AppTypography.bodyLarge.copyWith(
                                    color: AppColors.neutral90,
                                    fontWeight: isSelected 
                                        ? FontWeight.w600 
                                        : FontWeight.normal,
                                  ),
                                ),
                                Text(
                                  LocalizationService.getLanguageName(locale.languageCode),
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.neutral60,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isSelected)
                            const Icon(
                              Icons.check_circle,
                              color: AppColors.primary60,
                              size: 20,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (!isLast) _buildDivider(),
              ],
            );
          }(),
        ],
        
        const SizedBox(height: 4),
      ],
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 16,
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.neutral20,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  color: AppColors.neutral70,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTypography.bodyLarge.copyWith(
                        color: AppColors.neutral90,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.neutral60,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: AppColors.neutral40,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 1,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      color: AppColors.neutral20,
    );
  }

  Future<void> _changeLanguage(BuildContext context, String languageCode) async {
    try {
      // Show loading state
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Text('settings.language.loading'.tr()),
            ],
          ),
          duration: const Duration(seconds: 2),
          backgroundColor: AppColors.primary60,
          behavior: SnackBarBehavior.floating,
        ),
      );
      
      // Call setLocale directly - this is the simplest way
      final newLocale = Locale(languageCode);
      await context.setLocale(newLocale);
      
      // Save preference
      await LocalizationService.saveLanguage(languageCode);
      
      if (context.mounted) {
        // Hide loading snackbar
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('settings.language.changed'.tr()),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        // Hide loading snackbar
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('settings.language.changeError'.tr()),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}