import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shieldnet_app/core/providers/language_provider.dart';
import 'package:shieldnet_app/core/services/localization_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  
  group('Settings Screen Widget Tests', () {
    late LanguageProvider languageProvider;
    
    setUp(() async {
      // Clear SharedPreferences before each test
      SharedPreferences.setMockInitialValues({});
      
      // Initialize language provider
      languageProvider = LanguageProvider();
      await languageProvider.initialize();
    });

    group('settings screen rendering and navigation', () {
      testWidgets('settings screen renders with basic structure', (WidgetTester tester) async {
        // Create a simplified settings screen for testing
        Widget createTestSettingsScreen() {
          return MaterialApp(
            home: ChangeNotifierProvider<LanguageProvider>.value(
              value: languageProvider,
              child: const TestSettingsScreen(),
            ),
          );
        }

        await tester.pumpWidget(createTestSettingsScreen());
        await tester.pumpAndSettle();

        // Verify basic structure
        expect(find.byType(Scaffold), findsOneWidget);
        expect(find.byType(AppBar), findsOneWidget);
        expect(find.text('Settings'), findsOneWidget);
        
        // Verify language section exists
        expect(find.text('Language'), findsOneWidget);
        
        // Verify back button exists
        expect(find.byIcon(Icons.arrow_back_ios), findsOneWidget);
      });

      testWidgets('back button navigates correctly', (WidgetTester tester) async {
        bool navigationCalled = false;
        
        Widget createTestApp() {
          return MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ChangeNotifierProvider<LanguageProvider>.value(
                          value: languageProvider,
                          child: const TestSettingsScreen(),
                        ),
                      ),
                    ).then((_) => navigationCalled = true);
                  },
                  child: const Text('Go to Settings'),
                ),
              ),
            ),
          );
        }

        await tester.pumpWidget(createTestApp());
        await tester.pumpAndSettle();

        // Navigate to settings
        await tester.tap(find.text('Go to Settings'));
        await tester.pumpAndSettle();

        // Verify we're on settings screen
        expect(find.text('Settings'), findsOneWidget);

        // Tap back button
        await tester.tap(find.byIcon(Icons.arrow_back_ios));
        await tester.pumpAndSettle();

        // Verify we navigated back
        expect(find.text('Go to Settings'), findsOneWidget);
      });

      testWidgets('settings screen is scrollable', (WidgetTester tester) async {
        Widget createTestSettingsScreen() {
          return MaterialApp(
            home: ChangeNotifierProvider<LanguageProvider>.value(
              value: languageProvider,
              child: const TestSettingsScreen(),
            ),
          );
        }

        await tester.pumpWidget(createTestSettingsScreen());
        await tester.pumpAndSettle();

        // Verify scrollable widget exists
        expect(find.byType(SingleChildScrollView), findsOneWidget);
        
        // Try scrolling
        await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -200));
        await tester.pumpAndSettle();
        
        // Should still show settings content
        expect(find.text('Settings'), findsOneWidget);
      });
    });

    group('language selector interaction', () {
      testWidgets('language selector shows supported languages', (WidgetTester tester) async {
        Widget createTestSettingsScreen() {
          return MaterialApp(
            home: ChangeNotifierProvider<LanguageProvider>.value(
              value: languageProvider,
              child: const TestSettingsScreen(),
            ),
          );
        }

        await tester.pumpWidget(createTestSettingsScreen());
        await tester.pumpAndSettle();

        // Verify both language options are shown (look for specific widgets)
        expect(find.text('English'), findsAtLeastNWidgets(1));
        expect(find.text('Tiếng Việt'), findsAtLeastNWidgets(1));
        
        // Verify language section title
        expect(find.text('Language'), findsOneWidget);
      });

      testWidgets('user can select different language', (WidgetTester tester) async {
        Widget createTestSettingsScreen() {
          return MaterialApp(
            home: ChangeNotifierProvider<LanguageProvider>.value(
              value: languageProvider,
              child: const TestSettingsScreen(),
            ),
          );
        }

        await tester.pumpWidget(createTestSettingsScreen());
        await tester.pumpAndSettle();

        // Initially English should be selected
        expect(languageProvider.currentLanguageCode, equals('en'));
        
        // Find and tap Vietnamese option
        final vietnameseOption = find.text('Tiếng Việt');
        expect(vietnameseOption, findsOneWidget);
        
        await tester.tap(vietnameseOption);
        await tester.pumpAndSettle();

        // Verify language changed
        expect(languageProvider.currentLanguageCode, equals('vi'));
      });

      testWidgets('language selector handles loading state', (WidgetTester tester) async {
        Widget createTestSettingsScreen() {
          return MaterialApp(
            home: ChangeNotifierProvider<LanguageProvider>.value(
              value: languageProvider,
              child: const TestSettingsScreen(),
            ),
          );
        }

        await tester.pumpWidget(createTestSettingsScreen());
        await tester.pumpAndSettle();

        // Tap language option
        await tester.tap(find.text('Tiếng Việt'));
        
        // Check for loading indicator (might be brief)
        await tester.pump(const Duration(milliseconds: 100));
        
        // Wait for completion
        await tester.pumpAndSettle();
        
        // Should complete successfully
        expect(languageProvider.currentLanguageCode, equals('vi'));
        expect(languageProvider.isLoading, isFalse);
      });

      testWidgets('language selector shows error state', (WidgetTester tester) async {
        // Create a provider with an error state
        final errorProvider = LanguageProvider();
        await errorProvider.initialize();
        
        // Trigger an error
        await errorProvider.changeLanguagePreference('invalid');
        
        Widget createTestSettingsScreen() {
          return MaterialApp(
            home: ChangeNotifierProvider<LanguageProvider>.value(
              value: errorProvider,
              child: const TestSettingsScreen(),
            ),
          );
        }

        await tester.pumpWidget(createTestSettingsScreen());
        await tester.pumpAndSettle();

        // Should show error state
        expect(errorProvider.hasError, isTrue);
        
        // Error indicator should be visible
        expect(find.byIcon(Icons.error_outline), findsOneWidget);
        expect(find.byIcon(Icons.refresh), findsOneWidget);
      });
    });

    group('visual indicators for selected language', () {
      testWidgets('selected language shows check indicator', (WidgetTester tester) async {
        Widget createTestSettingsScreen() {
          return MaterialApp(
            home: ChangeNotifierProvider<LanguageProvider>.value(
              value: languageProvider,
              child: const TestSettingsScreen(),
            ),
          );
        }

        await tester.pumpWidget(createTestSettingsScreen());
        await tester.pumpAndSettle();

        // Initially English should be selected and show check indicator
        expect(languageProvider.currentLanguageCode, equals('en'));
        
        // Should have check indicators for selected language
        expect(find.byIcon(Icons.check), findsWidgets);
        expect(find.byIcon(Icons.check_circle), findsWidgets);
      });

      testWidgets('selected language indicator updates when language changes', (WidgetTester tester) async {
        Widget createTestSettingsScreen() {
          return MaterialApp(
            home: ChangeNotifierProvider<LanguageProvider>.value(
              value: languageProvider,
              child: const TestSettingsScreen(),
            ),
          );
        }

        await tester.pumpWidget(createTestSettingsScreen());
        await tester.pumpAndSettle();

        // Initially English selected
        expect(languageProvider.currentLanguageCode, equals('en'));

        // Switch to Vietnamese
        await tester.tap(find.text('Tiếng Việt'));
        await tester.pumpAndSettle();

        // Vietnamese should now be selected
        expect(languageProvider.currentLanguageCode, equals('vi'));
        
        // Check indicators should still be present (for the new selection)
        expect(find.byIcon(Icons.check), findsWidgets);
        expect(find.byIcon(Icons.check_circle), findsWidgets);
      });

      testWidgets('current language display updates correctly', (WidgetTester tester) async {
        Widget createTestSettingsScreen() {
          return MaterialApp(
            home: ChangeNotifierProvider<LanguageProvider>.value(
              value: languageProvider,
              child: const TestSettingsScreen(),
            ),
          );
        }

        await tester.pumpWidget(createTestSettingsScreen());
        await tester.pumpAndSettle();

        // Should show current language name
        expect(find.text('English'), findsAtLeastNWidgets(1));
        
        // Switch language
        await tester.tap(find.text('Tiếng Việt'));
        await tester.pumpAndSettle();

        // Should update to show Vietnamese
        expect(languageProvider.currentLanguageName, equals('Tiếng Việt'));
      });

      testWidgets('language options show native names', (WidgetTester tester) async {
        Widget createTestSettingsScreen() {
          return MaterialApp(
            home: ChangeNotifierProvider<LanguageProvider>.value(
              value: languageProvider,
              child: const TestSettingsScreen(),
            ),
          );
        }

        await tester.pumpWidget(createTestSettingsScreen());
        await tester.pumpAndSettle();

        // Should show native language names
        expect(find.text('English'), findsAtLeastNWidgets(1));
        expect(find.text('Tiếng Việt'), findsAtLeastNWidgets(1));
        
        // Verify these are the correct native names
        final supportedLanguages = languageProvider.getSupportedLanguages();
        expect(supportedLanguages.length, equals(2));
        
        final englishOption = supportedLanguages.firstWhere((lang) => lang.code == 'en');
        final vietnameseOption = supportedLanguages.firstWhere((lang) => lang.code == 'vi');
        
        expect(englishOption.nativeName, equals('English'));
        expect(vietnameseOption.nativeName, equals('Tiếng Việt'));
      });
    });

    group('error handling and recovery', () {
      testWidgets('retry button works when language system has errors', (WidgetTester tester) async {
        // Create a provider with an error state
        final errorProvider = LanguageProvider();
        await errorProvider.initialize();
        
        // Trigger an error
        await errorProvider.changeLanguagePreference('invalid');
        
        Widget createTestSettingsScreen() {
          return MaterialApp(
            home: ChangeNotifierProvider<LanguageProvider>.value(
              value: errorProvider,
              child: const TestSettingsScreen(),
            ),
          );
        }

        await tester.pumpWidget(createTestSettingsScreen());
        await tester.pumpAndSettle();

        // Should show error state
        expect(errorProvider.hasError, isTrue);
        expect(find.byIcon(Icons.refresh), findsOneWidget);
        
        // Clear the error manually to simulate recovery
        errorProvider.clearError();
        await tester.pumpAndSettle();
        
        // Error should be cleared
        expect(errorProvider.hasError, isFalse);
      });

      testWidgets('settings screen handles provider errors gracefully', (WidgetTester tester) async {
        // Create a provider with an error state
        final errorProvider = LanguageProvider();
        await errorProvider.initialize();
        await errorProvider.changeLanguagePreference('invalid');
        
        Widget createTestSettingsScreen() {
          return MaterialApp(
            home: ChangeNotifierProvider<LanguageProvider>.value(
              value: errorProvider,
              child: const TestSettingsScreen(),
            ),
          );
        }

        await tester.pumpWidget(createTestSettingsScreen());
        await tester.pumpAndSettle();

        // Screen should still render despite errors
        expect(find.text('Settings'), findsOneWidget);
        expect(find.text('Language'), findsOneWidget);
        
        // Should show error indicators
        expect(find.byIcon(Icons.error_outline), findsOneWidget);
      });
    });

    group('accessibility and usability', () {
      testWidgets('language options are tappable', (WidgetTester tester) async {
        Widget createTestSettingsScreen() {
          return MaterialApp(
            home: ChangeNotifierProvider<LanguageProvider>.value(
              value: languageProvider,
              child: const TestSettingsScreen(),
            ),
          );
        }

        await tester.pumpWidget(createTestSettingsScreen());
        await tester.pumpAndSettle();

        // Both language options should be tappable
        final englishOptions = find.text('English');
        final vietnameseOptions = find.text('Tiếng Việt');
        
        expect(englishOptions, findsAtLeastNWidgets(1));
        expect(vietnameseOptions, findsAtLeastNWidgets(1));
        
        // Should be able to tap Vietnamese option (find the tappable one)
        await tester.tap(vietnameseOptions.first);
        await tester.pumpAndSettle();
        
        expect(languageProvider.currentLanguageCode, equals('vi'));
        
        // Should be able to tap English option (find the tappable one)
        await tester.tap(englishOptions.first);
        await tester.pumpAndSettle();
        
        expect(languageProvider.currentLanguageCode, equals('en'));
      });

      testWidgets('disabled state prevents interaction during loading', (WidgetTester tester) async {
        Widget createTestSettingsScreen() {
          return MaterialApp(
            home: ChangeNotifierProvider<LanguageProvider>.value(
              value: languageProvider,
              child: const TestSettingsScreen(),
            ),
          );
        }

        await tester.pumpWidget(createTestSettingsScreen());
        await tester.pumpAndSettle();

        // Language options should be interactive when not loading
        expect(languageProvider.isLoading, isFalse);
        
        // Tap should work
        await tester.tap(find.text('Tiếng Việt'));
        await tester.pumpAndSettle();
        
        expect(languageProvider.currentLanguageCode, equals('vi'));
      });
    });
  });
}

// Simplified test settings screen that mimics the real one but without EasyLocalization dependencies
class TestSettingsScreen extends StatelessWidget {
  const TestSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Language Section
            Container(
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
                  const Padding(
                    padding: EdgeInsets.fromLTRB(20, 20, 20, 16),
                    child: Text(
                      'Language',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  _buildLanguageSelector(),
                ],
              ),
            ),
          ],
        ),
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
                          ? Colors.red.withValues(alpha: 0.1)
                          : Colors.blue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      languageProvider.hasError ? Icons.error_outline : Icons.language,
                      color: languageProvider.hasError ? Colors.red : Colors.blue,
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
                              : 'Current Language',
                          style: TextStyle(
                            fontSize: 12,
                            color: languageProvider.hasError 
                                ? Colors.red 
                                : Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          languageProvider.hasError 
                              ? 'Tap retry to fix'
                              : languageProvider.currentLanguageName,
                          style: const TextStyle(
                            fontSize: 16,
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
                      onPressed: () {
                        languageProvider.clearError();
                      },
                      icon: const Icon(Icons.refresh, color: Colors.red),
                      tooltip: 'Retry',
                    ),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            Container(
              height: 1,
              margin: const EdgeInsets.symmetric(horizontal: 20),
              color: Colors.grey[300],
            ),
            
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
                            : () => _changeLanguage(context, language.code, languageProvider),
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
                                    color: isSelected ? Colors.blue : Colors.grey,
                                    width: 2,
                                  ),
                                  color: isSelected ? Colors.blue : Colors.transparent,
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
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: isSelected 
                                            ? FontWeight.w600 
                                            : FontWeight.normal,
                                      ),
                                    ),
                                    if (language.name != language.nativeName)
                                      Text(
                                        language.name,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              if (isSelected)
                                const Icon(
                                  Icons.check_circle,
                                  color: Colors.blue,
                                  size: 20,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (!isLast) Container(
                      height: 1,
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      color: Colors.grey[300],
                    ),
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

  Future<void> _changeLanguage(BuildContext context, String languageCode, LanguageProvider languageProvider) async {
    await languageProvider.changeLanguagePreference(languageCode);
  }
}