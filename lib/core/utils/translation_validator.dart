import 'package:flutter/foundation.dart';
import 'package:easy_localization/easy_localization.dart';
import 'logger.dart';

/// Utility class for validating translations and providing development feedback
class TranslationValidator {
  static final Set<String> _reportedMissingKeys = <String>{};
  static final Set<String> _reportedErrors = <String>{};
  
  /// Validate a translation key and provide development feedback
  static String validateAndTranslate(String key, {
    Map<String, String>? namedArgs,
    String? gender,
    int? count,
  }) {
    try {
      String translation;
      
      // Get translation based on parameters
      if (count != null) {
        translation = key.plural(count);
      } else if (namedArgs != null) {
        translation = key.tr(namedArgs: namedArgs);
      } else if (gender != null) {
        translation = key.tr(gender: gender);
      } else {
        translation = key.tr();
      }
      
      // Check if translation is missing
      if (translation == key && !_isValidTranslationKey(key)) {
        _handleMissingTranslation(key);
        return _getDevModeTranslation(key, namedArgs);
      }
      
      return translation;
      
    } catch (e) {
      _handleTranslationError(key, e);
      return _getDevModeTranslation(key, namedArgs);
    }
  }
  
  /// Check if a translation key follows valid patterns
  static bool _isValidTranslationKey(String key) {
    // Valid keys should contain dots for hierarchical structure
    // or be known simple keys
    return key.contains('.') || _isKnownSimpleKey(key);
  }
  
  /// Check if a simple key is known to exist
  static bool _isKnownSimpleKey(String key) {
    const knownSimpleKeys = ['appTitle'];
    return knownSimpleKeys.contains(key);
  }
  
  /// Handle missing translation with development feedback
  static void _handleMissingTranslation(String key) {
    // Only report each missing key once to avoid spam
    if (_reportedMissingKeys.contains(key)) return;
    
    _reportedMissingKeys.add(key);
    AppLogger.warning('Missing translation for key: "$key"');
    
    if (kDebugMode) {
      // In debug mode, provide more detailed feedback
      AppLogger.debug('🔍 MISSING TRANSLATION: "$key"');
      
      // Suggest possible fixes
      if (key.contains('.')) {
        final parts = key.split('.');
        AppLogger.debug('   Check translation files for path: ${parts.join(' > ')}');
      } else {
        AppLogger.debug('   Add "$key" to translation files');
      }
    }
  }
  
  /// Handle translation errors with development feedback
  static void _handleTranslationError(String key, dynamic error) {
    final errorKey = '$key:$error';
    
    // Only report each error once to avoid spam
    if (_reportedErrors.contains(errorKey)) return;
    
    _reportedErrors.add(errorKey);
    AppLogger.error('Translation error for key "$key": $error');
    
    if (kDebugMode) {
      AppLogger.debug('❌ TRANSLATION ERROR: "$key" - $error');
    }
  }
  
  /// Get development mode translation with visual indicators
  static String _getDevModeTranslation(String key, Map<String, String>? namedArgs) {
    if (kDebugMode) {
      // In development, show clear indicators
      final baseText = '🔍 ${_formatKeyForDisplay(key)}';
      
      if (namedArgs != null && namedArgs.isNotEmpty) {
        final paramString = namedArgs.entries
            .map((e) => '${e.key}=${e.value}')
            .join(', ');
        return '$baseText ($paramString)';
      }
      
      return baseText;
    }
    
    // In production, return formatted key
    return _formatKeyForDisplay(key);
  }
  
  /// Format translation key for display when translation is missing
  static String _formatKeyForDisplay(String key) {
    // Convert dot notation to readable text
    // e.g., "common.buttons.save" -> "Save"
    final parts = key.split('.');
    final lastPart = parts.last;
    
    // Convert camelCase to readable text
    final readable = lastPart.replaceAllMapped(
      RegExp(r'([A-Z])'),
      (match) => ' ${match.group(1)}',
    ).trim();
    
    // Capitalize first letter
    if (readable.isNotEmpty) {
      return readable[0].toUpperCase() + readable.substring(1);
    }
    
    return key;
  }
  
  /// Validate a list of translation keys
  static Future<ValidationResult> validateTranslationKeys(List<String> keys) async {
    final missingKeys = <String>[];
    final errorKeys = <String>[];
    final validKeys = <String>[];
    
    for (final key in keys) {
      try {
        final translation = key.tr();
        
        if (translation == key && !_isValidTranslationKey(key)) {
          missingKeys.add(key);
        } else {
          validKeys.add(key);
        }
      } catch (e) {
        errorKeys.add(key);
        AppLogger.error('Validation error for key "$key": $e');
      }
    }
    
    final result = ValidationResult(
      totalKeys: keys.length,
      validKeys: validKeys,
      missingKeys: missingKeys,
      errorKeys: errorKeys,
    );
    
    if (kDebugMode) {
      _logValidationResult(result);
    }
    
    return result;
  }
  
  /// Log validation results in development mode
  static void _logValidationResult(ValidationResult result) {
    AppLogger.info('Translation validation completed:');
    AppLogger.info('  Total keys: ${result.totalKeys}');
    AppLogger.info('  Valid keys: ${result.validKeys.length}');
    AppLogger.info('  Missing keys: ${result.missingKeys.length}');
    AppLogger.info('  Error keys: ${result.errorKeys.length}');
    
    if (result.missingKeys.isNotEmpty) {
      AppLogger.warning('Missing translation keys:');
      for (final key in result.missingKeys) {
        AppLogger.warning('  - $key');
      }
    }
    
    if (result.errorKeys.isNotEmpty) {
      AppLogger.error('Translation keys with errors:');
      for (final key in result.errorKeys) {
        AppLogger.error('  - $key');
      }
    }
  }
  
  /// Clear reported keys (useful for testing)
  static void clearReportedKeys() {
    _reportedMissingKeys.clear();
    _reportedErrors.clear();
  }
  
  /// Get statistics about translation validation
  static Map<String, int> getValidationStats() {
    return {
      'reportedMissingKeys': _reportedMissingKeys.length,
      'reportedErrors': _reportedErrors.length,
    };
  }
  
  /// Check if a key has been reported as missing
  static bool isKeyReportedAsMissing(String key) {
    return _reportedMissingKeys.contains(key);
  }
  
  /// Check if a key has been reported with errors
  static bool isKeyReportedWithError(String key) {
    return _reportedErrors.any((errorKey) => errorKey.startsWith('$key:'));
  }
}

/// Result of translation validation
class ValidationResult {
  final int totalKeys;
  final List<String> validKeys;
  final List<String> missingKeys;
  final List<String> errorKeys;
  
  const ValidationResult({
    required this.totalKeys,
    required this.validKeys,
    required this.missingKeys,
    required this.errorKeys,
  });
  
  /// Check if validation passed (no missing or error keys)
  bool get isValid => missingKeys.isEmpty && errorKeys.isEmpty;
  
  /// Get success rate as percentage
  double get successRate => totalKeys > 0 ? (validKeys.length / totalKeys) * 100 : 0;
  
  @override
  String toString() {
    return 'ValidationResult(total: $totalKeys, valid: ${validKeys.length}, '
           'missing: ${missingKeys.length}, errors: ${errorKeys.length})';
  }
}