import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';

import 'features/onboarding/presentation/pages/onboarding_screen.dart';
import 'features/home/presentation/home_page.dart';
import 'features/link_scanner/data/services/link_interceptor_service.dart';
import 'app/theme/app_theme.dart';
import 'app/router/app_router.dart';
import 'core/services/bubble_scan_service.dart';
import 'core/services/onboarding_service.dart';
import 'core/services/localization_service.dart';
import 'core/providers/language_provider.dart';
import 'core/widgets/translation_error_recovery.dart';
import 'core/utils/logger.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  // Initialize SharedPreferences for app data storage
  await SharedPreferences.getInstance();

  // Setup bubble scan service handler EARLY before runApp
  BubbleScanService.setupHandler();

  // Bật logging link interceptor để bắt link từ các app khác
  try {
    await LinkInterceptorService.enableLinkInterceptor();
  } catch (e) {
    AppLogger.error('Failed to enable link interceptor: $e');
  }

  // Cấu hình status bar trong suốt
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent, // Status bar trong suốt
      statusBarIconBrightness: Brightness.dark, // Icon màu đen
      statusBarBrightness: Brightness.light, // Cho iOS
    ),
  );

  // Get initial locale from LocalizationService with error handling
  Locale initialLocale;
  try {
    initialLocale = await LocalizationService.getSavedLanguage();
    AppLogger.info('Successfully loaded initial locale: ${initialLocale.languageCode}');
  } catch (e) {
    AppLogger.error('Failed to load initial locale: $e');
    initialLocale = LocalizationService.defaultLocale;
    AppLogger.info('Using default locale as fallback: ${initialLocale.languageCode}');
  }

  // Validate translation files availability
  try {
    final isValid = await LocalizationService.validateTranslationFiles();
    if (!isValid) {
      AppLogger.warning('Translation files validation failed, but continuing with embedded translations');
    }
  } catch (e) {
    AppLogger.error('Translation files validation error: $e');
  }

  runApp(
    EasyLocalization(
      supportedLocales: LocalizationService.getSupportedLocales(),
      path: 'assets/translations',
      fallbackLocale: LocalizationService.defaultLocale,
      startLocale: initialLocale,
      errorWidget: (FlutterError? error) {
        AppLogger.error('EasyLocalization error: $error');
        return MaterialApp(
          home: Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  const Text('Translation System Error'),
                  const SizedBox(height: 8),
                  Text('$error'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      // Restart the app
                      main();
                    },
                    child: const Text('Restart App'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    BubbleScanService.initialize(_navigatorKey);
  }

  @override
  void dispose() {
    BubbleScanService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) => LanguageProvider()..initialize(),
        ),
      ],
      child: Consumer<LanguageProvider>(
        builder: (context, languageProvider, child) {
          return TranslationErrorRecovery(
            onRetry: () {
              // Refresh the app after error recovery
              setState(() {});
            },
            child: MaterialApp(
              navigatorKey: _navigatorKey,
              title: 'ShieldNet',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.theme,
              localizationsDelegates: context.localizationDelegates,
              supportedLocales: context.supportedLocales,
              locale: languageProvider.currentLocale, // Use LanguageProvider's locale instead of context.locale
              // Use AppRouter for route generation
              onGenerateRoute: AppRouter.onGenerateRoute,
              // Show loading indicator while language is changing
              builder: (context, widget) {
                if (languageProvider.isLoading) {
                  return Scaffold(
                    body: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const CircularProgressIndicator(),
                          const SizedBox(height: 16),
                          Text(
                            context.safeTranslate('settings.language.loading', 
                                fallback: 'Changing language...'),
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  );
                }
                
                // Wrap with debug banner in development
                Widget finalWidget = widget ?? const SizedBox.shrink();
                if (kDebugMode) {
                  finalWidget = TranslationDebugBanner(child: finalWidget);
                }
                
                return finalWidget;
              },
              // Sử dụng FutureBuilder để check onboarding thay vì SplashScreen
              home: FutureBuilder<bool>(
                future: _initializeApp(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    // Hiển thị loading đơn giản thay vì splash screen
                    return const Scaffold(
                      body: Center(
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }
                  
                  if (snapshot.hasError) {
                    AppLogger.error('App initialization error: ${snapshot.error}');
                    return Scaffold(
                      body: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.error, size: 64, color: Colors.red),
                            const SizedBox(height: 16),
                            const Text('App Initialization Error'),
                            const SizedBox(height: 8),
                            Text('${snapshot.error}'),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () {
                                setState(() {});
                              },
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  
                  final isOnboarded = snapshot.data ?? false;
                  return isOnboarded ? const HomePage() : const OnboardingScreen();
                },
              ),
              routes: {
                '/onboarding': (context) => const OnboardingScreen(),
                '/home': (context) => const HomePage(),
              },
            ),
          );
        },
      ),
    );
  }

  /// Initialize app with error handling
  Future<bool> _initializeApp() async {
    try {
      // Check onboarding status
      final isOnboarded = await OnboardingService.isOnboarded();
      
      // Validate language system health
      final health = await LocalizationService.getLanguageSystemHealth();
      if (health['status'] != 'healthy') {
        AppLogger.warning('Language system health issues detected: ${health['error']}');
      }
      
      return isOnboarded;
    } catch (e) {
      AppLogger.error('App initialization failed: $e');
      rethrow;
    }
  }
}