import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:shieldnet_app/core/services/localization_service.dart';
import 'package:shieldnet_app/core/services/translation_cache_service.dart';

void main() {
  group('Quick Translation Test', () {
    setUpAll(() async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues({});
    });

    test('Translation files can be loaded correctly', () async {
      final cacheService = TranslationCacheService();

      // Test loading English translations
      final englishTranslations = await cacheService.loadTranslations('en');
      expect(englishTranslations, isNotNull);
      expect(englishTranslations!.containsKey('appTitle'), isTrue);
      expect(englishTranslations['appTitle'], equals('ShieldNet'));

      // Test loading Vietnamese translations
      final vietnameseTranslations = await cacheService.loadTranslations('vi');
      expect(vietnameseTranslations, isNotNull);
      expect(vietnameseTranslations!.containsKey('appTitle'), isTrue);
      expect(vietnameseTranslations['appTitle'], equals('ShieldNet'));

      print('✅ English translations loaded successfully');
      print('✅ Vietnamese translations loaded successfully');
      print('✅ Translation system is working correctly!');
    });

    test('Locale configuration is correct', () {
      final supportedLocales = LocalizationService.getSupportedLocales();
      expect(supportedLocales.length, equals(2));
      
      final englishLocale = supportedLocales.firstWhere((l) => l.languageCode == 'en');
      final vietnameseLocale = supportedLocales.firstWhere((l) => l.languageCode == 'vi');
      
      expect(englishLocale.countryCode, isNull); // Should be null for simple locale
      expect(vietnameseLocale.countryCode, isNull); // Should be null for simple locale
      
      print('✅ Locale configuration is correct');
      print('✅ English locale: ${englishLocale.toString()}');
      print('✅ Vietnamese locale: ${vietnameseLocale.toString()}');
    });
  });
}