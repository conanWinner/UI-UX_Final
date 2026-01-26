import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../core/utils/translation_validator.dart';
import '../../core/services/translation_cache_service.dart';

/// Enhanced localization helper that works with EasyLocalization and caching
class AppLocalizations {
  final Locale locale;
  static final TranslationCacheService _cacheService = TranslationCacheService();

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return AppLocalizations(context.locale);
  }

  /// Get translated string using EasyLocalization with error handling and caching
  String translate(String key) {
    // Try cache first for better performance
    final cachedTranslation = _cacheService.getCachedTranslation(locale.languageCode, key);
    if (cachedTranslation != null) {
      return cachedTranslation;
    }
    
    // Fall back to EasyLocalization with validation
    return TranslationValidator.validateAndTranslate(key);
  }
  
  /// Get translated string with parameters using EasyLocalization with error handling and caching
  String translateWithParams(String key, Map<String, String> params) {
    // For parameterized translations, we still use EasyLocalization directly
    // as caching parameterized strings is more complex
    return TranslationValidator.validateAndTranslate(key, namedArgs: params);
  }
  
  /// Get translated string with gender support with error handling
  String translateWithGender(String key, String gender) {
    return TranslationValidator.validateAndTranslate(key, gender: gender);
  }
  
  /// Get plural translation with error handling
  String translatePlural(String key, int count) {
    return TranslationValidator.validateAndTranslate(key, count: count);
  }
  
  /// Convenience method for getting strings (backward compatibility)
  String? get(String key) => translate(key);

  /// Get current language code
  String get languageCode => locale.languageCode;
  
  /// Check if current language is Vietnamese
  bool get isVietnamese => languageCode == 'vi';
  
  /// Check if current language is English
  bool get isEnglish => languageCode == 'en';

  /// Validate that all required translation keys exist
  static Future<List<String>> validateTranslationKeys(List<String> requiredKeys) async {
    final result = await TranslationValidator.validateTranslationKeys(requiredKeys);
    return result.missingKeys;
  }

  /// Get translation validation statistics
  static Map<String, int> getValidationStats() {
    return TranslationValidator.getValidationStats();
  }

  /// Get cache performance metrics
  static CachePerformanceMetrics getCacheMetrics() {
    return _cacheService.getPerformanceMetrics();
  }

  /// Get cache health status
  static CacheHealthStatus getCacheHealth() {
    return _cacheService.getCacheHealth();
  }

  /// Clear translation cache
  static void clearTranslationCache() {
    _cacheService.clearCache();
  }
}

