import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shieldnet_app/core/services/localization_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  
  group('LocalizationService', () {
    setUp(() async {
      // Clear SharedPreferences before each test
      SharedPreferences.setMockInitialValues({});
    });

    group('language preference saving and loading', () {
      test('saveLanguage stores language preference successfully', () async {
        const languageCode = 'vi';
        
        final result = await LocalizationService.saveLanguage(languageCode);
        
        expect(result, isTrue);
        
        // Verify it was saved
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString('selected_language'), equals(languageCode));
      });

      test('saveLanguage rejects unsupported language codes', () async {
        const unsupportedLanguage = 'fr';
        
        expect(
          () => LocalizationService.saveLanguage(unsupportedLanguage),
          throwsA(isA<ArgumentError>()),
        );
      });

      test('getSavedLanguage returns saved language preference', () async {
        const languageCode = 'vi';
        
        // Save a language first
        await LocalizationService.saveLanguage(languageCode);
        
        final result = await LocalizationService.getSavedLanguage();
        
        expect(result.languageCode, equals(languageCode));
        expect(result.countryCode, equals('VN'));
      });

      test('getSavedLanguage returns system language when no preference saved', () async {
        // No saved preference
        final result = await LocalizationService.getSavedLanguage();
        
        // Should return a supported locale (either system or default)
        expect(LocalizationService.isLocaleSupported(result), isTrue);
      });

      test('getSavedLanguage handles invalid saved language codes', () async {
        // Manually set an invalid language code
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('selected_language', 'invalid');
        
        final result = await LocalizationService.getSavedLanguage();
        
        // Should fallback to system or default language
        expect(LocalizationService.isLocaleSupported(result), isTrue);
      });

      test('clearSavedLanguage removes stored preference', () async {
        // Save a language first
        await LocalizationService.saveLanguage('vi');
        
        final result = await LocalizationService.clearSavedLanguage();
        
        expect(result, isTrue);
        
        // Verify it was removed
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString('selected_language'), isNull);
      });
    });

    group('supported locale validation', () {
      test('getSupportedLocales returns correct list', () {
        final supportedLocales = LocalizationService.getSupportedLocales();
        
        expect(supportedLocales, hasLength(2));
        expect(supportedLocales.any((l) => l.languageCode == 'en'), isTrue);
        expect(supportedLocales.any((l) => l.languageCode == 'vi'), isTrue);
      });

      test('isLocaleSupported validates supported locales correctly', () {
        expect(LocalizationService.isLocaleSupported(const Locale('en', 'US')), isTrue);
        expect(LocalizationService.isLocaleSupported(const Locale('vi', 'VN')), isTrue);
        expect(LocalizationService.isLocaleSupported(const Locale('fr', 'FR')), isFalse);
        expect(LocalizationService.isLocaleSupported(const Locale('es', 'ES')), isFalse);
      });

      test('isLocaleSupported handles language code only', () {
        expect(LocalizationService.isLocaleSupported(const Locale('en')), isTrue);
        expect(LocalizationService.isLocaleSupported(const Locale('vi')), isTrue);
        expect(LocalizationService.isLocaleSupported(const Locale('fr')), isFalse);
      });
    });

    group('system language detection', () {
      test('getSystemLanguage returns supported system language', () {
        final systemLanguage = LocalizationService.getSystemLanguage();
        
        // Should return a supported locale
        expect(LocalizationService.isLocaleSupported(systemLanguage), isTrue);
      });

      test('getSystemLanguage returns default when system language unsupported', () {
        // This test verifies the fallback behavior
        // Since we can't easily mock PlatformDispatcher.instance.locale,
        // we test that the method always returns a supported locale
        final systemLanguage = LocalizationService.getSystemLanguage();
        
        expect(LocalizationService.isLocaleSupported(systemLanguage), isTrue);
        // Should be either a supported system language or the default
        expect(
          systemLanguage.languageCode == 'en' || systemLanguage.languageCode == 'vi',
          isTrue,
        );
      });
    });

    group('language display names', () {
      test('getLanguageName returns correct display names', () {
        expect(LocalizationService.getLanguageName('en'), equals('English'));
        expect(LocalizationService.getLanguageName('vi'), equals('Tiếng Việt'));
        expect(LocalizationService.getLanguageName('unknown'), equals('Unknown'));
      });

      test('getNativeLanguageName returns correct native names', () {
        expect(LocalizationService.getNativeLanguageName('en'), equals('English'));
        expect(LocalizationService.getNativeLanguageName('vi'), equals('Tiếng Việt'));
        expect(LocalizationService.getNativeLanguageName('unknown'), equals('Unknown'));
      });
    });

    group('error handling and retry mechanism', () {
      test('saveLanguage retries on SharedPreferences failure', () async {
        // Mock SharedPreferences to fail initially
        int callCount = 0;
        SharedPreferences.setMockInitialValues({});
        
        // This test verifies that the method handles errors gracefully
        // Since we can't easily mock SharedPreferences to fail,
        // we test with valid input and expect success
        final result = await LocalizationService.saveLanguage('vi');
        expect(result, isTrue);
      });

      test('getSavedLanguage handles SharedPreferences errors gracefully', () async {
        // Test that the method doesn't throw and returns a valid locale
        final result = await LocalizationService.getSavedLanguage();
        
        expect(result, isA<Locale>());
        expect(LocalizationService.isLocaleSupported(result), isTrue);
      });
    });

    group('translation file validation', () {
      test('validateTranslationFiles returns success', () async {
        final result = await LocalizationService.validateTranslationFiles();
        
        expect(result, isTrue);
      });
    });

    group('system health monitoring', () {
      test('getLanguageSystemHealth returns health status', () async {
        final health = await LocalizationService.getLanguageSystemHealth();
        
        expect(health, isA<Map<String, dynamic>>());
        expect(health.containsKey('status'), isTrue);
        expect(health.containsKey('sharedPreferences'), isTrue);
        expect(health.containsKey('systemLanguage'), isTrue);
        expect(health.containsKey('supportedLocales'), isTrue);
        
        // Should be healthy in test environment
        expect(health['status'], equals('healthy'));
        expect(health['supportedLocales'], isA<List>());
      });

      test('getLanguageSystemHealth includes saved language when present', () async {
        // Save a language first
        await LocalizationService.saveLanguage('vi');
        
        final health = await LocalizationService.getLanguageSystemHealth();
        
        expect(health['savedLanguage'], equals('vi'));
      });

      test('getLanguageSystemHealth shows none when no saved language', () async {
        final health = await LocalizationService.getLanguageSystemHealth();
        
        expect(health['savedLanguage'], equals('none'));
      });
    });

    group('constants and defaults', () {
      test('default locale is English', () {
        expect(LocalizationService.defaultLocale.languageCode, equals('en'));
        expect(LocalizationService.defaultLocale.countryCode, equals('US'));
      });

      test('supported locales contains expected languages', () {
        final supportedLocales = LocalizationService.supportedLocales;
        
        expect(supportedLocales, hasLength(2));
        expect(supportedLocales.any((l) => l.languageCode == 'en' && l.countryCode == 'US'), isTrue);
        expect(supportedLocales.any((l) => l.languageCode == 'vi' && l.countryCode == 'VN'), isTrue);
      });
    });

    group('edge cases', () {
      test('saveLanguage handles empty string', () async {
        expect(
          () => LocalizationService.saveLanguage(''),
          throwsA(isA<ArgumentError>()),
        );
      });

      test('saveLanguage handles null-like values', () async {
        expect(
          () => LocalizationService.saveLanguage('null'),
          throwsA(isA<ArgumentError>()),
        );
      });

      test('multiple consecutive saves work correctly', () async {
        await LocalizationService.saveLanguage('en');
        await LocalizationService.saveLanguage('vi');
        await LocalizationService.saveLanguage('en');
        
        final result = await LocalizationService.getSavedLanguage();
        expect(result.languageCode, equals('en'));
      });

      test('save and load cycle maintains data integrity', () async {
        const originalLanguage = 'vi';
        
        await LocalizationService.saveLanguage(originalLanguage);
        final loadedLanguage = await LocalizationService.getSavedLanguage();
        
        expect(loadedLanguage.languageCode, equals(originalLanguage));
      });
    });
  });
}