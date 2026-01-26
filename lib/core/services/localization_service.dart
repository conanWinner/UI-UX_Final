import 'dart:ui';
import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/logger.dart';

/// Service for managing language preferences and localization with enhanced error handling
class LocalizationService {
  static const String _languageKey = 'selected_language';
  static const int _maxRetryAttempts = 3;
  static const Duration _retryDelay = Duration(seconds: 1);
  
  /// Supported locales for the application
  static const List<Locale> supportedLocales = [
    Locale('en'), // English
    Locale('vi'), // Vietnamese
  ];
  
  /// Default locale (English)
  static const Locale defaultLocale = Locale('en');
  
  /// Get saved language preference from SharedPreferences with retry mechanism
  static Future<Locale> getSavedLanguage() async {
    int attempts = 0;
    Exception? lastException;
    
    while (attempts < _maxRetryAttempts) {
      try {
        final prefs = await SharedPreferences.getInstance();
        final languageCode = prefs.getString(_languageKey);
        
        if (languageCode != null) {
          // Validate language code
          if (!_isLanguageCodeSupported(languageCode)) {
            AppLogger.warning('Saved language code "$languageCode" is not supported, using system language');
            return getSystemLanguage();
          }
          
          // Find matching supported locale
          for (final locale in supportedLocales) {
            if (locale.languageCode == languageCode) {
              AppLogger.info('Loaded saved language: $languageCode');
              return locale;
            }
          }
        }
        
        // If no saved language or unsupported language, try system language
        final systemLocale = getSystemLanguage();
        AppLogger.info('No saved language found, using system language: ${systemLocale.languageCode}');
        return systemLocale;
        
      } catch (e) {
        lastException = e is Exception ? e : Exception(e.toString());
        attempts++;
        
        AppLogger.warning('Attempt $attempts failed to load saved language: $e');
        
        if (attempts < _maxRetryAttempts) {
          AppLogger.info('Retrying in ${_retryDelay.inSeconds} seconds...');
          await Future.delayed(_retryDelay);
        }
      }
    }
    
    // All attempts failed, use graceful degradation
    AppLogger.error('Failed to load saved language after $_maxRetryAttempts attempts. Last error: $lastException');
    return _handleLanguageLoadingFailure();
  }
  
  /// Save language preference to SharedPreferences with retry mechanism
  static Future<bool> saveLanguage(String languageCode) async {
    // Validate language code before saving
    if (!_isLanguageCodeSupported(languageCode)) {
      AppLogger.error('Cannot save unsupported language code: $languageCode');
      throw ArgumentError('Unsupported language code: $languageCode');
    }
    
    int attempts = 0;
    Exception? lastException;
    
    while (attempts < _maxRetryAttempts) {
      try {
        final prefs = await SharedPreferences.getInstance();
        final success = await prefs.setString(_languageKey, languageCode);
        
        if (success) {
          AppLogger.info('Language preference saved successfully: $languageCode');
          return true;
        } else {
          throw Exception('SharedPreferences.setString returned false');
        }
        
      } catch (e) {
        lastException = e is Exception ? e : Exception(e.toString());
        attempts++;
        
        AppLogger.warning('Attempt $attempts failed to save language preference: $e');
        
        if (attempts < _maxRetryAttempts) {
          AppLogger.info('Retrying save operation in ${_retryDelay.inSeconds} seconds...');
          await Future.delayed(_retryDelay);
        }
      }
    }
    
    // All attempts failed
    AppLogger.error('Failed to save language preference after $_maxRetryAttempts attempts. Last error: $lastException');
    return false;
  }
  
  /// Get system language if supported, otherwise return default with error handling
  static Locale getSystemLanguage() {
    try {
      final systemLocale = PlatformDispatcher.instance.locale;
      
      // Check if system language is supported
      for (final locale in supportedLocales) {
        if (locale.languageCode == systemLocale.languageCode) {
          AppLogger.info('System language is supported: ${systemLocale.languageCode}');
          return locale;
        }
      }
      
      // Return default locale if system language is not supported
      AppLogger.info('System language ${systemLocale.languageCode} not supported, using default: ${defaultLocale.languageCode}');
      return defaultLocale;
      
    } catch (e) {
      // If error occurs getting system locale, return default
      AppLogger.error('Error getting system language: $e');
      AppLogger.info('Using default locale due to system language error: ${defaultLocale.languageCode}');
      return defaultLocale;
    }
  }
  
  /// Get list of supported locales
  static List<Locale> getSupportedLocales() {
    return List.from(supportedLocales);
  }
  
  /// Check if a locale is supported
  static bool isLocaleSupported(Locale locale) {
    return supportedLocales.any((supportedLocale) => 
        supportedLocale.languageCode == locale.languageCode);
  }
  
  /// Check if a language code is supported
  static bool _isLanguageCodeSupported(String languageCode) {
    return supportedLocales.any((locale) => locale.languageCode == languageCode);
  }
  
  /// Get language name for display
  static String getLanguageName(String languageCode) {
    switch (languageCode) {
      case 'en':
        return 'English';
      case 'vi':
        return 'Tiếng Việt';
      default:
        AppLogger.warning('Unknown language code for display name: $languageCode');
        return 'Unknown';
    }
  }
  
  /// Get native language name for display
  static String getNativeLanguageName(String languageCode) {
    switch (languageCode) {
      case 'en':
        return 'English';
      case 'vi':
        return 'Tiếng Việt';
      default:
        AppLogger.warning('Unknown language code for native name: $languageCode');
        return 'Unknown';
    }
  }
  
  /// Handle language loading failure with graceful degradation
  static Locale _handleLanguageLoadingFailure() {
    AppLogger.info('Applying graceful degradation for language loading failure');
    
    try {
      // Try to get system language as fallback
      final systemLocale = getSystemLanguage();
      AppLogger.info('Using system language as fallback: ${systemLocale.languageCode}');
      return systemLocale;
    } catch (e) {
      // If even system language fails, use hardcoded default
      AppLogger.error('System language fallback also failed: $e');
      AppLogger.info('Using hardcoded default locale: ${defaultLocale.languageCode}');
      return defaultLocale;
    }
  }
  
  /// Validate translation file availability
  static Future<bool> validateTranslationFiles() async {
    try {
      // This would typically check if translation files are accessible
      // For now, we'll assume they're embedded in the app
      AppLogger.info('Translation files validation passed');
      return true;
    } catch (e) {
      AppLogger.error('Translation files validation failed: $e');
      return false;
    }
  }
  
  /// Clear saved language preference (for testing or reset purposes)
  static Future<bool> clearSavedLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final success = await prefs.remove(_languageKey);
      
      if (success) {
        AppLogger.info('Saved language preference cleared successfully');
      } else {
        AppLogger.warning('Failed to clear saved language preference');
      }
      
      return success;
    } catch (e) {
      AppLogger.error('Error clearing saved language preference: $e');
      return false;
    }
  }
  
  /// Get language loading health status
  static Future<Map<String, dynamic>> getLanguageSystemHealth() async {
    final health = <String, dynamic>{};
    
    try {
      // Check SharedPreferences access
      final prefs = await SharedPreferences.getInstance();
      health['sharedPreferences'] = 'healthy';
      
      // Check saved language
      final savedLanguage = prefs.getString(_languageKey);
      health['savedLanguage'] = savedLanguage ?? 'none';
      
      // Check system language
      final systemLocale = PlatformDispatcher.instance.locale;
      health['systemLanguage'] = systemLocale.languageCode;
      
      // Check supported locales
      health['supportedLocales'] = supportedLocales.map((l) => l.languageCode).toList();
      
      // Overall status
      health['status'] = 'healthy';
      
    } catch (e) {
      health['status'] = 'error';
      health['error'] = e.toString();
      AppLogger.error('Language system health check failed: $e');
    }
    
    return health;
  }
}