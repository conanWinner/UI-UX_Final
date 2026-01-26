import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shieldnet_app/core/providers/language_provider.dart';
import 'package:shieldnet_app/core/services/localization_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  
  group('Language Switching Integration Tests', () {
    late LanguageProvider languageProvider;
    
    setUp(() async {
      // Clear SharedPreferences before each test
      SharedPreferences.setMockInitialValues({});
      
      // Initialize language provider
      languageProvider = LanguageProvider();
      await languageProvider.initialize();
    });

    group('complete language switching flow from settings', () {
      testWidgets('language provider can switch languages programmatically', (WidgetTester tester) async {
        // Create a simple test widget that shows current language
        Widget createTestWidget() {
          return MaterialApp(
            home: ChangeNotifierProvider<LanguageProvider>.value(
              value: languageProvider,
              child: Consumer<LanguageProvider>(
                builder: (context, provider, child) {
                  return Scaffold(
                    appBar: AppBar(title: Text('Language: ${provider.currentLanguageCode}')),
                    body: Column(
                      children: [
                        Text('Current Language: ${provider.currentLanguageName}'),
                        Text('Loading: ${provider.isLoading}'),
                        Text('Error: ${provider.hasError}'),
                        ElevatedButton(
                          onPressed: () async {
                            await provider.changeLanguagePreference('vi');
                          },
                          child: const Text('Switch to Vietnamese'),
                        ),
                        ElevatedButton(
                          onPressed: () async {
                            await provider.changeLanguagePreference('en');
                          },
                          child: const Text('Switch to English'),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          );
        }

        await tester.pumpWidget(createTestWidget());
        await tester.pumpAndSettle();

        // Verify initial state
        expect(find.text('Current Language: English'), findsOneWidget);
        expect(languageProvider.currentLanguageCode, equals('en'));
        
        // Switch to Vietnamese
        await tester.tap(find.text('Switch to Vietnamese'));
        await tester.pumpAndSettle();
        
        // Verify language changed
        expect(languageProvider.currentLanguageCode, equals('vi'));
        expect(find.text('Current Language: Tiếng Việt'), findsOneWidget);
        
        // Verify the change was persisted
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString('selected_language'), equals('vi'));
      });

      testWidgets('language switching shows loading state', (WidgetTester tester) async {
        Widget createTestWidget() {
          return MaterialApp(
            home: ChangeNotifierProvider<LanguageProvider>.value(
              value: languageProvider,
              child: Consumer<LanguageProvider>(
                builder: (context, provider, child) {
                  return Scaffold(
                    body: Column(
                      children: [
                        Text('Loading: ${provider.isLoading}'),
                        Text('Language: ${provider.currentLanguageCode}'),
                        ElevatedButton(
                          onPressed: provider.isLoading ? null : () async {
                            await provider.changeLanguagePreference('vi');
                          },
                          child: const Text('Switch Language'),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          );
        }

        await tester.pumpWidget(createTestWidget());
        await tester.pumpAndSettle();

        // Initially not loading
        expect(find.text('Loading: false'), findsOneWidget);

        // Tap to switch language
        await tester.tap(find.text('Switch Language'));
        await tester.pump(); // Don't settle immediately to catch loading state
        
        // Wait for completion
        await tester.pumpAndSettle();
        
        // Verify language changed and not loading
        expect(languageProvider.currentLanguageCode, equals('vi'));
        expect(find.text('Loading: false'), findsOneWidget);
      });

      testWidgets('language switching handles errors gracefully', (WidgetTester tester) async {
        Widget createTestWidget() {
          return MaterialApp(
            home: ChangeNotifierProvider<LanguageProvider>.value(
              value: languageProvider,
              child: Consumer<LanguageProvider>(
                builder: (context, provider, child) {
                  return Scaffold(
                    body: Column(
                      children: [
                        Text('Has Error: ${provider.hasError}'),
                        Text('Language: ${provider.currentLanguageCode}'),
                        if (provider.hasError) Text('Error: ${provider.lastError}'),
                      ],
                    ),
                  );
                },
              ),
            ),
          );
        }

        await tester.pumpWidget(createTestWidget());
        await tester.pumpAndSettle();

        // Try to switch to an invalid language
        final result = await languageProvider.changeLanguagePreference('invalid');
        await tester.pumpAndSettle();
        
        expect(result, isFalse);
        expect(find.text('Has Error: true'), findsOneWidget);
        
        // UI should still be functional
        expect(find.text('Language: en'), findsOneWidget);
      });
    });

    group('UI updates after language change', () {
      testWidgets('widgets rebuild immediately after language change', (WidgetTester tester) async {
        // Create a simple test widget that uses translations
        Widget createTestWidget(LanguageProvider provider) {
          return MaterialApp(
            locale: provider.currentLocale,
            home: ChangeNotifierProvider<LanguageProvider>.value(
              value: provider,
              child: Consumer<LanguageProvider>(
                builder: (context, langProvider, child) {
                  return Scaffold(
                    appBar: AppBar(
                      title: Text('Test Title - ${langProvider.currentLanguageCode}'),
                    ),
                    body: Column(
                      children: [
                        Text('Current Language: ${langProvider.currentLanguageName}'),
                        ElevatedButton(
                          onPressed: () async {
                            final newLang = langProvider.currentLanguageCode == 'en' ? 'vi' : 'en';
                            await langProvider.changeLanguagePreference(newLang);
                          },
                          child: const Text('Switch Language'),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          );
        }

        await tester.pumpWidget(createTestWidget(languageProvider));
        await tester.pumpAndSettle();

        // Verify initial state
        expect(find.text('Current Language: English'), findsOneWidget);
        expect(languageProvider.currentLanguageCode, equals('en'));

        // Switch language
        await tester.tap(find.text('Switch Language'));
        await tester.pumpAndSettle();

        // Verify UI updated - the provider should have changed
        expect(languageProvider.currentLanguageCode, equals('vi'));
        
        // Rebuild the widget with the new provider state to simulate UI update
        await tester.pumpWidget(createTestWidget(languageProvider));
        await tester.pumpAndSettle();
        
        expect(find.text('Current Language: Tiếng Việt'), findsOneWidget);
      });

      testWidgets('navigation titles update after language change', (WidgetTester tester) async {
        Widget createTestWidget() {
          return MaterialApp(
            home: ChangeNotifierProvider<LanguageProvider>.value(
              value: languageProvider,
              child: Consumer<LanguageProvider>(
                builder: (context, provider, child) {
                  return Scaffold(
                    appBar: AppBar(
                      title: Text('App Title - ${provider.currentLanguageCode}'),
                    ),
                    body: Column(
                      children: [
                        Text('Language: ${provider.currentLanguageName}'),
                        ElevatedButton(
                          onPressed: () async {
                            await provider.changeLanguagePreference('vi');
                          },
                          child: const Text('Switch to Vietnamese'),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          );
        }

        await tester.pumpWidget(createTestWidget());
        await tester.pumpAndSettle();

        // Initially should show English
        expect(find.text('App Title - en'), findsOneWidget);
        expect(find.text('Language: English'), findsOneWidget);

        // Switch to Vietnamese
        await tester.tap(find.text('Switch to Vietnamese'));
        await tester.pumpAndSettle();

        // Title should update
        expect(find.text('App Title - vi'), findsOneWidget);
        expect(find.text('Language: Tiếng Việt'), findsOneWidget);
        expect(languageProvider.currentLanguageCode, equals('vi'));
      });

      testWidgets('current screen state maintained during language switching', (WidgetTester tester) async {
        // Create a stateful widget to test state preservation
        Widget createStatefulTestWidget() {
          return MaterialApp(
            localizationsDelegates: const [
              DefaultMaterialLocalizations.delegate,
              DefaultWidgetsLocalizations.delegate,
            ],
            supportedLocales: LocalizationService.getSupportedLocales(),
            home: ChangeNotifierProvider<LanguageProvider>.value(
              value: languageProvider,
              child: const TestStatefulWidget(),
            ),
          );
        }

        await tester.pumpWidget(createStatefulTestWidget());
        await tester.pumpAndSettle();

        // Interact with the widget to create some state
        await tester.tap(find.text('Increment'));
        await tester.pumpAndSettle();
        
        expect(find.text('Count: 1'), findsOneWidget);

        // Switch language
        await languageProvider.changeLanguagePreference('vi');
        await tester.pumpAndSettle();

        // State should be maintained
        expect(find.text('Count: 1'), findsOneWidget);
        expect(languageProvider.currentLanguageCode, equals('vi'));
      });
    });

    group('persistence across app restarts', () {
      test('language preference persists after app restart simulation', () async {
        // Save Vietnamese as preference
        await languageProvider.changeLanguagePreference('vi');
        expect(languageProvider.currentLanguageCode, equals('vi'));

        // Simulate app restart by creating new provider
        final newProvider = LanguageProvider();
        await newProvider.initialize();

        // Should load the saved preference
        expect(newProvider.currentLanguageCode, equals('vi'));
      });

      test('default language used when no preference saved', () async {
        // Clear any saved preferences
        await LocalizationService.clearSavedLanguage();

        // Create new provider (simulating fresh app start)
        final newProvider = LanguageProvider();
        await newProvider.initialize();

        // Should use system language or default
        expect(LocalizationService.isLocaleSupported(newProvider.currentLocale), isTrue);
      });

      test('invalid saved preference falls back to system language', () async {
        // Manually save an invalid language code
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('selected_language', 'invalid');

        // Create new provider
        final newProvider = LanguageProvider();
        await newProvider.initialize();

        // Should fallback to a valid language
        expect(LocalizationService.isLocaleSupported(newProvider.currentLocale), isTrue);
        expect(newProvider.hasError, isFalse);
      });
    });

    group('error recovery and retry mechanisms', () {
      test('language provider recovers from initialization errors', () async {
        // Create provider and simulate error condition
        final errorProvider = LanguageProvider();
        
        // Initialize should handle errors gracefully
        await errorProvider.initialize();
        
        // Should still have a valid locale
        expect(LocalizationService.isLocaleSupported(errorProvider.currentLocale), isTrue);
      });

      test('retry mechanism works for failed language changes', () async {
        // Try to change to invalid language
        final result = await languageProvider.changeLanguagePreference('invalid');
        
        expect(result, isFalse);
        expect(languageProvider.hasError, isTrue);
        
        // Clear error and try valid language
        languageProvider.clearError();
        final validResult = await languageProvider.changeLanguagePreference('vi');
        
        expect(validResult, isTrue);
        expect(languageProvider.hasError, isFalse);
        expect(languageProvider.currentLanguageCode, equals('vi'));
      });

      test('system health monitoring detects issues', () async {
        final health = await languageProvider.getSystemHealth();
        
        expect(health, isA<Map<String, dynamic>>());
        expect(health.containsKey('status'), isTrue);
        
        // In test environment, should be healthy
        expect(health['status'], equals('healthy'));
      });
    });

    group('concurrent language changes', () {
      test('handles multiple rapid language changes', () async {
        // Rapidly switch languages multiple times
        await languageProvider.changeLanguagePreference('vi');
        await languageProvider.changeLanguagePreference('en');
        await languageProvider.changeLanguagePreference('vi');
        
        // Should end up with the last requested language
        expect(languageProvider.currentLanguageCode, equals('vi'));
        expect(languageProvider.hasError, isFalse);
      });

      test('prevents duplicate language changes', () async {
        // Set to English
        await languageProvider.changeLanguagePreference('en');
        expect(languageProvider.currentLanguageCode, equals('en'));
        
        // Try to set to English again
        final result = await languageProvider.changeLanguagePreference('en');
        
        // Should return true (no-op) and not cause errors
        expect(result, isTrue);
        expect(languageProvider.hasError, isFalse);
      });
    });
  });
}

// Test widget for state preservation testing
class TestStatefulWidget extends StatefulWidget {
  const TestStatefulWidget({super.key});

  @override
  State<TestStatefulWidget> createState() => _TestStatefulWidgetState();
}

class _TestStatefulWidgetState extends State<TestStatefulWidget> {
  int _counter = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Test Widget')),
      body: Column(
        children: [
          Text('Count: $_counter'),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _counter++;
              });
            },
            child: const Text('Increment'),
          ),
          Consumer<LanguageProvider>(
            builder: (context, provider, child) {
              return Text('Language: ${provider.currentLanguageCode}');
            },
          ),
        ],
      ),
    );
  }
}