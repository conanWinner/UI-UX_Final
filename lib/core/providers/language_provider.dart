import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../services/localization_service.dart';
import '../services/translation_cache_service.dart';
import '../services/language_performance_monitor.dart';
import '../utils/logger.dart';

/// Provider for managing language state and changes with enhanced error handling and performance monitoring
class LanguageProvider extends ChangeNotifier {
  Locale _currentLocale = LocalizationService.defaultLocale;
  bool _isLoading = false;
  String? _lastError;
  int _retryCount = 0;
  static const int _maxRetries = 3;
  
  // Performance and caching services
  final TranslationCacheService _cacheService = TranslationCacheService();
  final LanguagePerformanceMonitor _performanceMonitor = LanguagePerformanceMonitor();
  
  /// Get current locale
  Locale get currentLocale => _currentLocale;
  
  /// Get loading state
  bool get isLoading => _isLoading;
  
  /// Get last error message
  String? get lastError => _lastError;
  
  /// Get retry count
  int get retryCount => _retryCount;
  
  /// Check if there are errors
  bool get hasError => _lastError != null;
  
  /// Get current language code
  String get currentLanguageCode => _currentLocale.languageCode;
  
  /// Get current language display name
  String get currentLanguageName => 
      LocalizationService.getLanguageName(_currentLocale.languageCode);
  
  /// Initialize the provider and load saved language with error handling
  Future<void> initialize() async {
    _setLoading(true);
    _clearError();
    
    try {
      AppLogger.info('Initializing LanguageProvider...');
      
      // Validate translation system health first
      final health = await LocalizationService.getLanguageSystemHealth();
      if (health['status'] != 'healthy') {
        AppLogger.warning('Language system health check failed: ${health['error']}');
      }
      
      _currentLocale = await LocalizationService.getSavedLanguage();
      
      // Preload translations for current locale and system locale
      final preloadLocales = <String>{_currentLocale.languageCode};
      final systemLocale = LocalizationService.getSystemLanguage();
      preloadLocales.add(systemLocale.languageCode);
      
      await _cacheService.preloadTranslations(preloadLocales.toList());
      
      AppLogger.info('LanguageProvider initialized with locale: ${_currentLocale.languageCode}');
      
      _retryCount = 0; // Reset retry count on success
      
    } catch (e) {
      _handleError('Failed to initialize language provider', e);
      
      // Use graceful degradation
      try {
        _currentLocale = LocalizationService.getSystemLanguage();
        AppLogger.info('Using system language as fallback: ${_currentLocale.languageCode}');
      } catch (fallbackError) {
        AppLogger.error('System language fallback also failed: $fallbackError');
        _currentLocale = LocalizationService.defaultLocale;
        AppLogger.info('Using default locale as final fallback: ${_currentLocale.languageCode}');
      }
    } finally {
      _setLoading(false);
    }
  }
  
  /// Change language and persist the preference with retry mechanism and performance monitoring
  Future<bool> changeLanguage(String languageCode, BuildContext context) async {
    // Validate language code
    final newLocale = Locale(languageCode);
    if (!LocalizationService.isLocaleSupported(newLocale)) {
      final error = 'Unsupported language code: $languageCode';
      AppLogger.error(error);
      _setError(error);
      return false;
    }

    // Don't change if it's already the current language
    if (_currentLocale.languageCode == languageCode) {
      AppLogger.info('Language already set to: $languageCode');
      return true;
    }
    
    _setLoading(true);
    _clearError();
    
    try {
      AppLogger.info('Changing language from ${_currentLocale.languageCode} to $languageCode');
      
      // Save language preference
      final saveSuccess = await LocalizationService.saveLanguage(languageCode);
      if (!saveSuccess) {
        throw Exception('Failed to save language preference');
      }
      
      // Update EasyLocalization - this is all we need!
      if (context.mounted) {
        await context.setLocale(newLocale);
        AppLogger.info('Language changed to: $languageCode');
      }
      
      // Update internal state
      _currentLocale = newLocale;
      
      _setLoading(false);
      return true;
      
    } catch (e) {
      AppLogger.error('Failed to change language: $e');
      _setError('Failed to change language: $e');
      _setLoading(false);
      return false;
    }
  }

  /// Change language without BuildContext (for use in settings or other contexts)
  /// Note: This will save the preference but UI update will happen on next app start
  Future<bool> changeLanguagePreference(String languageCode) async {
    // Validate language code
    final newLocale = Locale(languageCode);
    if (!LocalizationService.isLocaleSupported(newLocale)) {
      final error = 'Unsupported language code: $languageCode';
      AppLogger.error(error);
      _setError(error);
      return false;
    }

    // Don't change if it's already the current language
    if (_currentLocale.languageCode == languageCode) {
      AppLogger.info('Language already set to: $languageCode');
      return true;
    }
    
    _setLoading(true);
    _clearError();
    
    try {
      AppLogger.info('Changing language preference from ${_currentLocale.languageCode} to $languageCode');
      
      // Save language preference with retry mechanism
      final saveSuccess = await LocalizationService.saveLanguage(languageCode);
      if (!saveSuccess) {
        throw Exception('Failed to save language preference');
      }
      
      // Update current locale
      _currentLocale = newLocale;
      
      AppLogger.info('Language preference change completed successfully');
      _retryCount = 0; // Reset retry count on success
      return true;
      
    } catch (e) {
      _handleError('Failed to change language preference', e);
      return false;
    } finally {
      _setLoading(false);
    }
  }
  
  /// Load saved language preference with error handling
  Future<void> loadSavedLanguage() async {
    _setLoading(true);
    _clearError();
    
    try {
      AppLogger.info('Loading saved language preference...');
      _currentLocale = await LocalizationService.getSavedLanguage();
      AppLogger.info('Loaded saved language: ${_currentLocale.languageCode}');
      _retryCount = 0; // Reset retry count on success
    } catch (e) {
      _handleError('Failed to load saved language', e);
      
      // Use graceful degradation
      try {
        _currentLocale = LocalizationService.getSystemLanguage();
        AppLogger.info('Using system language as fallback: ${_currentLocale.languageCode}');
      } catch (fallbackError) {
        AppLogger.error('System language fallback also failed: $fallbackError');
        _currentLocale = LocalizationService.defaultLocale;
        AppLogger.info('Using default locale as final fallback: ${_currentLocale.languageCode}');
      }
    } finally {
      _setLoading(false);
    }
  }
  
  /// Retry last failed operation
  Future<bool> retryLastOperation(BuildContext? context) async {
    if (!hasError) {
      AppLogger.info('No error to retry');
      return true;
    }
    
    _retryCount++;
    AppLogger.info('Retrying last operation (attempt ${_retryCount + 1})');
    
    if (_retryCount >= _maxRetries) {
      AppLogger.warning('Maximum retry attempts reached');
      return false;
    }
    
    // Clear error and try to reload
    _clearError();
    
    if (context != null) {
      return await changeLanguage(_currentLocale.languageCode, context);
    } else {
      await loadSavedLanguage();
      return !hasError;
    }
  }
  
  /// Clear any errors
  void clearError() {
    _clearError();
    notifyListeners();
  }
  
  /// Get supported languages for UI display
  List<LanguageOption> getSupportedLanguages() {
    return LocalizationService.getSupportedLocales().map((locale) {
      return LanguageOption(
        code: locale.languageCode,
        name: LocalizationService.getLanguageName(locale.languageCode),
        nativeName: LocalizationService.getNativeLanguageName(locale.languageCode),
        locale: locale,
      );
    }).toList();
  }
  
  /// Check if a language is currently selected
  bool isLanguageSelected(String languageCode) {
    return _currentLocale.languageCode == languageCode;
  }
  
  /// Get language system health status
  Future<Map<String, dynamic>> getSystemHealth() async {
    return await LocalizationService.getLanguageSystemHealth();
  }
  
  /// Get translation cache performance metrics
  CachePerformanceMetrics getCacheMetrics() {
    return _cacheService.getPerformanceMetrics();
  }
  
  /// Get language switching performance statistics
  LanguagePerformanceStats getPerformanceStats() {
    return _performanceMonitor.getPerformanceStats();
  }
  
  /// Get cache health status
  CacheHealthStatus getCacheHealth() {
    return _cacheService.getCacheHealth();
  }
  
  /// Get performance health status
  PerformanceHealthStatus getPerformanceHealth() {
    return _performanceMonitor.getHealthStatus();
  }
  
  /// Clear translation cache
  void clearTranslationCache() {
    _cacheService.clearCache();
  }
  
  /// Clear performance history
  void clearPerformanceHistory() {
    _performanceMonitor.clearHistory();
  }
  
  /// Reset performance metrics
  void resetPerformanceMetrics() {
    _cacheService.resetMetrics();
    _performanceMonitor.clearHistory();
  }
  
  /// Get comprehensive system status for debugging
  Future<Map<String, dynamic>> getComprehensiveStatus() async {
    final systemHealth = await getSystemHealth();
    final cacheMetrics = getCacheMetrics();
    final performanceStats = getPerformanceStats();
    final cacheHealth = getCacheHealth();
    final performanceHealth = getPerformanceHealth();
    
    return {
      'currentLanguage': _currentLocale.languageCode,
      'isLoading': _isLoading,
      'hasError': hasError,
      'lastError': _lastError,
      'retryCount': _retryCount,
      'systemHealth': systemHealth,
      'cacheMetrics': {
        'hitRate': cacheMetrics.hitRate,
        'cacheSize': cacheMetrics.cacheSize,
        'memoryUsage': cacheMetrics.memoryUsageEstimate,
        'averageLoadTime': cacheMetrics.averageLoadTime?.inMilliseconds,
      },
      'performanceStats': {
        'totalSwitches': performanceStats.totalSwitches,
        'successRate': performanceStats.successRate,
        'averageDuration': performanceStats.averageDuration?.inMilliseconds,
        'slowSwitches': performanceStats.slowSwitches,
      },
      'cacheHealth': {
        'level': cacheHealth.level.toString(),
        'isHealthy': cacheHealth.isHealthy,
        'issuesCount': cacheHealth.issues.length,
      },
      'performanceHealth': {
        'level': performanceHealth.level.toString(),
        'isHealthy': performanceHealth.isHealthy,
        'issuesCount': performanceHealth.issues.length,
      },
    };
  }
  
  /// Private helper methods
  void _setLoading(bool loading) {
    if (_isLoading != loading) {
      _isLoading = loading;
      notifyListeners();
    }
  }
  
  void _setError(String error) {
    _lastError = error;
    notifyListeners();
  }
  
  void _clearError() {
    if (_lastError != null) {
      _lastError = null;
      notifyListeners();
    }
  }
  
  void _handleError(String message, dynamic error) {
    final fullError = '$message: $error';
    AppLogger.error(fullError);
    _setError(fullError);
  }
}

/// Model for language options in UI
class LanguageOption {
  final String code;
  final String name;
  final String nativeName;
  final Locale locale;
  
  const LanguageOption({
    required this.code,
    required this.name,
    required this.nativeName,
    required this.locale,
  });
  
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LanguageOption && other.code == code;
  }
  
  @override
  int get hashCode => code.hashCode;
}