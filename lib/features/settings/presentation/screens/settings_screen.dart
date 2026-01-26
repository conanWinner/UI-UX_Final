import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';

import '../../../../app/theme/color_schemes.dart';
import '../../../../app/theme/typography.dart';
import '../../../../app/theme/spacing.dart';
import '../../../../core/providers/language_provider.dart';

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
    return Consumer<LanguageProvider>(
      builder: (context, languageProvider, child) {
        final supportedLanguages = languageProvider.getSupportedLanguages();
        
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
                      color: languageProvider.hasError 
                          ? AppColors.error.withValues(alpha: 0.1)
                          : AppColors.primary60.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      languageProvider.hasError ? Icons.error_outline : Icons.language,
                      color: languageProvider.hasError ? AppColors.error : AppColors.primary60,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          languageProvider.hasError 
                              ? 'Language Error'
                              : 'settings.language.currentLanguage'.tr(),
                          style: AppTypography.bodySmall.copyWith(
                            color: languageProvider.hasError 
                                ? AppColors.error 
                                : AppColors.neutral60,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          languageProvider.hasError 
                              ? 'Tap retry to fix'
                              : languageProvider.currentLanguageName,
                          style: AppTypography.bodyLarge.copyWith(
                            color: AppColors.neutral90,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (languageProvider.isLoading)
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  else if (languageProvider.hasError)
                    IconButton(
                      onPressed: () async {
                        final success = await languageProvider.retryLastOperation(context);
                        if (context.mounted && success) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Language system recovered'),
                              backgroundColor: AppColors.success,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      },
                      icon: Icon(Icons.refresh, color: AppColors.error),
                      tooltip: 'Retry',
                    ),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            _buildDivider(),
            
            // Language Options
            for (final language in supportedLanguages) ...[
              () {
                final isSelected = languageProvider.isLanguageSelected(language.code);
                final isLast = language == supportedLanguages.last;
                
                return Column(
                  children: [
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: languageProvider.isLoading 
                            ? null 
                            : () => _changeLanguage(context, language.code),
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
                                      language.nativeName,
                                      style: AppTypography.bodyLarge.copyWith(
                                        color: AppColors.neutral90,
                                        fontWeight: isSelected 
                                            ? FontWeight.w600 
                                            : FontWeight.normal,
                                      ),
                                    ),
                                    if (language.name != language.nativeName)
                                      Text(
                                        language.name,
                                        style: AppTypography.bodySmall.copyWith(
                                          color: AppColors.neutral60,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              if (isSelected)
                                Icon(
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
      },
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
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    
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
      
      final success = await languageProvider.changeLanguage(languageCode, context);
      
      if (context.mounted) {
        // Hide loading snackbar
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('settings.language.changed'.tr()),
              backgroundColor: AppColors.success,
              behavior: SnackBarBehavior.floating,
            ),
          );
        } else {
          // Show error with retry option
          _showLanguageChangeError(context, languageCode, languageProvider);
        }
      }
    } catch (e) {
      if (context.mounted) {
        // Hide loading snackbar
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        _showLanguageChangeError(context, languageCode, languageProvider);
      }
    }
  }

  void _showLanguageChangeError(BuildContext context, String languageCode, LanguageProvider languageProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.error_outline, color: AppColors.error),
            const SizedBox(width: 8),
            Text('settings.language.changeError'.tr()),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(languageProvider.lastError ?? 'Unknown error occurred'),
            const SizedBox(height: 16),
            Text(
              'What you can try:',
              style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            const Text('• Check your device storage space'),
            const Text('• Close and reopen the app'),
            const Text('• Restart your device'),
            if (languageProvider.retryCount < 3) ...[
              const SizedBox(height: 8),
              Text(
                'Retry attempts: ${languageProvider.retryCount}/3',
                style: AppTypography.bodySmall.copyWith(color: AppColors.neutral60),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('common.buttons.cancel'.tr()),
          ),
          if (languageProvider.retryCount < 3)
            ElevatedButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await _retryLanguageChange(context, languageCode, languageProvider);
              },
              child: Text('common.buttons.retry'.tr()),
            ),
        ],
      ),
    );
  }

  Future<void> _retryLanguageChange(BuildContext context, String languageCode, LanguageProvider languageProvider) async {
    try {
      final success = await languageProvider.retryLastOperation(context);
      
      if (context.mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('settings.language.changed'.tr()),
              backgroundColor: AppColors.success,
              behavior: SnackBarBehavior.floating,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Retry failed. Please restart the app.'),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
              action: SnackBarAction(
                label: 'OK',
                textColor: Colors.white,
                onPressed: () {},
              ),
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Retry failed: $e'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}