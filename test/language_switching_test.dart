import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';

import 'package:shieldnet_app/core/providers/language_provider.dart';
import 'package:shieldnet_app/core/services/localization_service.dart';

void main() {
  group('Language Switching Test', () {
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

    testWidgets('Language switching updates UI immediately', (WidgetTester tester) async {
      final languageProvider = LanguageProvider();
      await languageProvider.initialize();

      // Create a test app with language switching capability
      final app = EasyLocalization(
        supportedLocales: const [Locale('en'), Locale('vi')],
        path: 'assets/translations',
        fallbackLocale: const Locale('en'),
        startLocale: const Locale('en'),
        child: ChangeNotifierProvider.value(
          value: languageProvider,
          child: MaterialApp(
            home: Builder(
              builder: (context) {
                return Consumer<LanguageProvider>(
                  builder: (context, provider, child) {
                    return Scaffold(
                      appBar: AppBar(
                        title: Text('Current: ${provider.currentLanguageCode}'),
                      ),
                      body: Column(
                        children: [
                          Text('Language: ${provider.currentLanguageName}'),
                          ElevatedButton(
                            onPressed: () async {
                              await provider.changeLanguage('vi', context);
                            },
                            child: const Text('Switch to Vietnamese'),
                          ),
                          ElevatedButton(
                            onPressed: () async {
                              await provider.changeLanguage('en', context);
                            },
                            child: const Text('Switch to English'),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      );

      await tester.pumpWidget(app);
      await tester.pumpAndSettle();

      // Initially should be English
      expect(find.text('Current: en'), findsOneWidget);
      expect(find.text('Language: English'), findsOneWidget);

      // Switch to Vietnamese
      await tester.tap(find.text('Switch to Vietnamese'));
      await tester.pumpAndSettle();

      // Should now show Vietnamese
      expect(find.text('Current: vi'), findsOneWidget);
      expect(find.text('Language: Tiếng Việt'), findsOneWidget);

      // Switch back to English
      await tester.tap(find.text('Switch to English'));
      await tester.pumpAndSettle();

      // Should be back to English
      expect(find.text('Current: en'), findsOneWidget);
      expect(find.text('Language: English'), findsOneWidget);

      print('✅ Language switching works correctly!');
      print('✅ UI updates immediately without restart');
    });

    testWidgets('Language preference persists', (WidgetTester tester) async {
      // Set Vietnamese as saved language
      await LocalizationService.saveLanguage('vi');

      final languageProvider = LanguageProvider();
      await languageProvider.initialize();

      // Should load Vietnamese from saved preference
      expect(languageProvider.currentLanguageCode, equals('vi'));
      expect(languageProvider.currentLanguageName, equals('Tiếng Việt'));

      print('✅ Language preference persists correctly');
    });
  });
}