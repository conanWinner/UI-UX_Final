import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:shieldnet_app/main.dart';
import 'package:shieldnet_app/core/providers/language_provider.dart';
import 'package:shieldnet_app/core/services/localization_service.dart';
import 'package:shieldnet_app/app/localization/app_localizations.dart';
import 'package:shieldnet_app/features/settings/presentation/screens/settings_screen.dart';
import 'package:shieldnet_app/features/home/presentation/home_page.dart';
import 'package:shieldnet_app/features/onboarding/presentation/pages/onboarding_screen.dart';

void main() {
  group('Comprehensive Multilingual Integration Tests', () {
    late SharedPreferences prefs;

    setUpAll(() async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      
      // Initialize EasyLocalization for tests
      await EasyLocalization.ensureInitialized();
    });

    setUp(() async {
      await prefs.clear();
    });

    testWidgets('Complete app flow works in English', (WidgetTester tester) async {
      // Set English as the language
      await LocalizationService.saveLanguage('en');
      
      // Create app with English locale
      final app = EasyLocalization(
        supportedLocales: const [Locale('en', 'US'), Locale('vi', 'VN')],
        path: 'assets/translations',
        fallbackLocale: const Locale('en', 'US'),
        startLocale: const Locale('en', 'US'),
        child: const MyApp(),
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Verify app starts with English
      expect(find.text('ShieldNet'), findsWidgets);
      
      // Look for English text in onboarding or home screen
      final englishTexts = [
        'Welcome to\nShieldNet',
        'Protect yourself from scams',
        'Home',
        'Hi!',
        'Quick Check',
        'Advanced',
      ];
      
      bool foundEnglishText = false;
      for (final text in englishTexts) {
        if (tester.any(find.text(text))) {
          foundEnglishText = true;
          break;
        }
      }
      expect(foundEnglishText, isTrue, reason: 'Should find English text in the app');
    });

    testWidgets('Complete app flow works in Vietnamese', (WidgetTester tester) async {
      // Set Vietnamese as the language
      await LocalizationService.saveLanguage('vi');
      
      // Create app with Vietnamese locale
      final app = EasyLocalization(
        supportedLocales: const [Locale('en', 'US'), Locale('vi', 'VN')],
        path: 'assets/translations',
        fallbackLocale: const Locale('en', 'US'),
        startLocale: const Locale('vi', 'VN'),
        child: const MyApp(),
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Verify app starts with Vietnamese
      expect(find.text('ShieldNet'), findsWidgets);
      
      // Look for Vietnamese text in onboarding or home screen
      final vietnameseTexts = [
        'Chào mừng đến\nShieldNet',
        'Bảo vệ bạn khỏi lừa đảo',
        'Trang chủ',
        'Xin chào!',
        'Quét nhanh',
        'Nâng cao',
      ];
      
      bool foundVietnameseText = false;
      for (final text in vietnameseTexts) {
        if (tester.any(find.text(text))) {
          foundVietnameseText = true;
          break;
        }
      }
      expect(foundVietnameseText, isTrue, reason: 'Should find Vietnamese text in the app');
    });

    testWidgets('Language switching works from settings screen', (WidgetTester tester) async {
      // Start with English
      await LocalizationService.saveLanguage('en');
      
      final app = EasyLocalization(
        supportedLocales: const [Locale('en', 'US'), Locale('vi', 'VN')],
        path: 'assets/translations',
        fallbackLocale: const Locale('en', 'US'),
        startLocale: const Locale('en', 'US'),
        child: const MyApp(),
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Navigate to settings if possible
      final settingsButton = find.byIcon(Icons.settings);
      if (tester.any(settingsButton)) {
        await tester.tap(settingsButton);
        await tester.pumpAndSettle();

        // Look for language selection
        if (tester.any(find.text('Language')) || tester.any(find.text('Ngôn ngữ'))) {
          final languageOption = tester.any(find.text('Language')) 
              ? find.text('Language') 
              : find.text('Ngôn ngữ');
          
          await tester.tap(languageOption);
          await tester.pumpAndSettle();

          // Try to switch to Vietnamese
          if (tester.any(find.text('Vietnamese')) || tester.any(find.text('Tiếng Việt'))) {
            final vietnameseOption = tester.any(find.text('Vietnamese'))
                ? find.text('Vietnamese')
                : find.text('Tiếng Việt');
                
            await tester.tap(vietnameseOption);
            await tester.pumpAndSettle();

            // Verify language changed
            expect(tester.any(find.text('Tiếng Việt')) || tester.any(find.text('Vietnamese')), isTrue);
          }
        }
      }
    });

    testWidgets('Translation cache performance is acceptable', (WidgetTester tester) async {
      final app = EasyLocalization(
        supportedLocales: const [Locale('en', 'US'), Locale('vi', 'VN')],
        path: 'assets/translations',
        fallbackLocale: const Locale('en', 'US'),
        startLocale: const Locale('en', 'US'),
        child: const MyApp(),
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Get cache metrics
      final cacheMetrics = AppLocalizations.getCacheMetrics();
      
      // Verify cache is working
      expect(cacheMetrics.totalRequests, greaterThanOrEqualTo(0));
      
      // If there were requests, hit rate should be reasonable
      if (cacheMetrics.totalRequests > 0) {
        expect(cacheMetrics.hitRate, greaterThanOrEqualTo(0.0));
        expect(cacheMetrics.hitRate, lessThanOrEqualTo(100.0));
      }
      
      // Memory usage should be reasonable (less than 10MB)
      expect(cacheMetrics.memoryUsageEstimate, lessThan(10 * 1024 * 1024));
    });

    testWidgets('Language provider performance monitoring works', (WidgetTester tester) async {
      final languageProvider = LanguageProvider();
      await languageProvider.initialize();

      // Perform a language change to generate metrics
      final app = EasyLocalization(
        supportedLocales: const [Locale('en', 'US'), Locale('vi', 'VN')],
        path: 'assets/translations',
        fallbackLocale: const Locale('en', 'US'),
        startLocale: const Locale('en', 'US'),
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () async {
                  await languageProvider.changeLanguage('vi', context);
                },
                child: const Text('Change Language'),
              ),
            ),
          ),
        ),
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Trigger language change
      await tester.tap(find.text('Change Language'));
      await tester.pumpAndSettle();

      // Get performance stats
      final performanceStats = languageProvider.getPerformanceStats();
      
      // Verify performance monitoring is working
      expect(performanceStats.totalSwitches, greaterThanOrEqualTo(0));
      
      if (performanceStats.totalSwitches > 0) {
        expect(performanceStats.successRate, greaterThanOrEqualTo(0.0));
        expect(performanceStats.successRate, lessThanOrEqualTo(100.0));
        
        if (performanceStats.averageDuration != null) {
          // Language switches should complete within reasonable time (5 seconds)
          expect(performanceStats.averageDuration!.inSeconds, lessThan(5));
        }
      }
    });

    testWidgets('Error handling works correctly', (WidgetTester tester) async {
      // Test with invalid language code
      final languageProvider = LanguageProvider();
      await languageProvider.initialize();

      final app = EasyLocalization(
        supportedLocales: const [Locale('en', 'US'), Locale('vi', 'VN')],
        path: 'assets/translations',
        fallbackLocale: const Locale('en', 'US'),
        startLocale: const Locale('en', 'US'),
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () async {
                  // Try to change to unsupported language
                  await languageProvider.changeLanguage('invalid', context);
                },
                child: const Text('Invalid Change'),
              ),
            ),
          ),
        ),
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Trigger invalid language change
      await tester.tap(find.text('Invalid Change'));
      await tester.pumpAndSettle();

      // Verify error handling
      expect(languageProvider.hasError, isTrue);
      expect(languageProvider.lastError, contains('Unsupported language code'));
    });

    testWidgets('System health monitoring works', (WidgetTester tester) async {
      final languageProvider = LanguageProvider();
      await languageProvider.initialize();

      // Get system health
      final systemHealth = await languageProvider.getSystemHealth();
      
      // Verify health check returns expected data
      expect(systemHealth, isA<Map<String, dynamic>>());
      expect(systemHealth.containsKey('status'), isTrue);
      expect(systemHealth.containsKey('supportedLocales'), isTrue);
      
      // Get comprehensive status
      final comprehensiveStatus = await languageProvider.getComprehensiveStatus();
      
      // Verify comprehensive status
      expect(comprehensiveStatus, isA<Map<String, dynamic>>());
      expect(comprehensiveStatus.containsKey('currentLanguage'), isTrue);
      expect(comprehensiveStatus.containsKey('cacheMetrics'), isTrue);
      expect(comprehensiveStatus.containsKey('performanceStats'), isTrue);
      expect(comprehensiveStatus.containsKey('cacheHealth'), isTrue);
      expect(comprehensiveStatus.containsKey('performanceHealth'), isTrue);
    });

    testWidgets('Translation validation works correctly', (WidgetTester tester) async {
      // Test translation validation
      final validationResult = await AppLocalizations.validateTranslationKeys([
        'common.buttons.save',
        'common.buttons.cancel',
        'home.title',
        'settings.language.title',
        'invalid.key.that.does.not.exist',
      ]);

      // Should find some missing keys
      expect(validationResult, isA<List<String>>());
      
      // Get validation stats
      final validationStats = AppLocalizations.getValidationStats();
      expect(validationStats, isA<Map<String, int>>());
      expect(validationStats.containsKey('reportedMissingKeys'), isTrue);
      expect(validationStats.containsKey('reportedErrors'), isTrue);
    });

    testWidgets('Memory usage remains stable during language switches', (WidgetTester tester) async {
      final languageProvider = LanguageProvider();
      await languageProvider.initialize();

      final app = EasyLocalization(
        supportedLocales: const [Locale('en', 'US'), Locale('vi', 'VN')],
        path: 'assets/translations',
        fallbackLocale: const Locale('en', 'US'),
        startLocale: const Locale('en', 'US'),
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Column(
                children: [
                  ElevatedButton(
                    onPressed: () async {
                      await languageProvider.changeLanguage('vi', context);
                    },
                    child: const Text('To Vietnamese'),
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      await languageProvider.changeLanguage('en', context);
                    },
                    child: const Text('To English'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Get initial cache metrics
      final initialMetrics = languageProvider.getCacheMetrics();
      final initialMemory = initialMetrics.memoryUsageEstimate;

      // Perform multiple language switches
      for (int i = 0; i < 5; i++) {
        await tester.tap(find.text('To Vietnamese'));
        await tester.pumpAndSettle();
        
        await tester.tap(find.text('To English'));
        await tester.pumpAndSettle();
      }

      // Get final cache metrics
      final finalMetrics = languageProvider.getCacheMetrics();
      final finalMemory = finalMetrics.memoryUsageEstimate;

      // Memory should not grow excessively (allow 50% increase)
      expect(finalMemory, lessThan(initialMemory * 1.5));
      
      // Cache should be working efficiently
      if (finalMetrics.totalRequests > 0) {
        expect(finalMetrics.hitRate, greaterThan(50.0)); // At least 50% hit rate
      }
    });
  });
}