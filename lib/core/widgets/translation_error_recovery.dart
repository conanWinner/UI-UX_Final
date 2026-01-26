import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../providers/language_provider.dart';
import '../utils/logger.dart';

/// Widget that provides error recovery for translation and language loading issues
class TranslationErrorRecovery extends StatelessWidget {
  final Widget child;
  final Widget? errorWidget;
  final VoidCallback? onRetry;
  
  const TranslationErrorRecovery({
    Key? key,
    required this.child,
    this.errorWidget,
    this.onRetry,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageProvider>(
      builder: (context, languageProvider, _) {
        // Show error recovery UI if there are errors
        if (languageProvider.hasError) {
          return errorWidget ?? _buildDefaultErrorWidget(context, languageProvider);
        }
        
        // Show loading indicator if loading
        if (languageProvider.isLoading) {
          return _buildLoadingWidget(context);
        }
        
        // Show normal content
        return child;
      },
    );
  }
  
  Widget _buildDefaultErrorWidget(BuildContext context, LanguageProvider languageProvider) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.language,
                  size: 64,
                  color: Theme.of(context).colorScheme.error,
                ),
                const SizedBox(height: 16),
                Text(
                  'Language Loading Error',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  languageProvider.lastError ?? 'Unknown error occurred',
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => _handleRetry(context, languageProvider),
                      icon: const Icon(Icons.refresh),
                      label: Text('Retry (${languageProvider.retryCount + 1}/3)'),
                    ),
                    const SizedBox(width: 16),
                    TextButton(
                      onPressed: () => _handleContinueWithError(context, languageProvider),
                      child: const Text('Continue Anyway'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildTroubleshootingTips(context),
              ],
            ),
          ),
        ),
      ),
    );
  }
  
  Widget _buildLoadingWidget(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(
                'Loading language settings...',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildTroubleshootingTips(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Troubleshooting Tips:',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            const Text('• Check your device storage space'),
            const Text('• Restart the app'),
            const Text('• Clear app data if problem persists'),
            const Text('• The app will use English as fallback'),
          ],
        ),
      ),
    );
  }
  
  Future<void> _handleRetry(BuildContext context, LanguageProvider languageProvider) async {
    AppLogger.info('User requested retry for language error');
    
    try {
      final success = await languageProvider.retryLastOperation(context);
      if (success) {
        AppLogger.info('Language error recovery successful');
        onRetry?.call();
      } else {
        AppLogger.warning('Language error recovery failed');
        _showRetryFailedSnackBar(context);
      }
    } catch (e) {
      AppLogger.error('Error during retry: $e');
      _showRetryFailedSnackBar(context);
    }
  }
  
  void _handleContinueWithError(BuildContext context, LanguageProvider languageProvider) {
    AppLogger.info('User chose to continue with language error');
    languageProvider.clearError();
    onRetry?.call();
  }
  
  void _showRetryFailedSnackBar(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Retry failed. Continuing with default language.'),
        backgroundColor: Colors.orange,
      ),
    );
  }
}

/// Mixin that provides translation error handling capabilities to widgets
mixin TranslationErrorHandler<T extends StatefulWidget> on State<T> {
  bool _hasShownError = false;
  
  /// Handle translation errors gracefully
  String handleTranslationError(String key, {String? fallback}) {
    if (!_hasShownError) {
      _hasShownError = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showTranslationErrorSnackBar(key);
      });
    }
    
    return fallback ?? _formatKeyForDisplay(key);
  }
  
  void _showTranslationErrorSnackBar(String key) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Translation error for: $key'),
          backgroundColor: Colors.orange,
          action: SnackBarAction(
            label: 'Dismiss',
            onPressed: () {
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
            },
          ),
        ),
      );
    }
  }
  
  String _formatKeyForDisplay(String key) {
    final parts = key.split('.');
    final lastPart = parts.last;
    
    final readable = lastPart.replaceAllMapped(
      RegExp(r'([A-Z])'),
      (match) => ' ${match.group(1)}',
    ).trim();
    
    if (readable.isNotEmpty) {
      return readable[0].toUpperCase() + readable.substring(1);
    }
    
    return key;
  }
}

/// Widget that shows a banner when translation issues are detected in development
class TranslationDebugBanner extends StatelessWidget {
  final Widget child;
  
  const TranslationDebugBanner({
    Key? key,
    required this.child,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Only show in debug mode
    if (!kDebugMode) {
      return child;
    }
    
    return Consumer<LanguageProvider>(
      builder: (context, languageProvider, _) {
        final hasIssues = languageProvider.hasError;
        
        if (!hasIssues) {
          return child;
        }
        
        return Banner(
          message: 'TRANSLATION ERROR',
          location: BannerLocation.topEnd,
          color: Colors.orange,
          child: child,
        );
      },
    );
  }
}

/// Extension to add error handling to BuildContext
extension TranslationErrorContext on BuildContext {
  /// Safely get translation with error handling
  String safeTranslate(String key, {String? fallback}) {
    try {
      return key.tr();
    } catch (e) {
      AppLogger.error('Translation error for key "$key": $e');
      return fallback ?? key.split('.').last;
    }
  }
  
  /// Show translation error dialog
  void showTranslationErrorDialog(String error) {
    showDialog(
      context: this,
      builder: (context) => AlertDialog(
        title: const Text('Translation Error'),
        content: Text(error),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}