import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shieldnet_app/core/services/app_monitor.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  
  group('AppMonitor', () {
    late AppMonitor appMonitor;
    late List<MethodCall> methodCalls;

    setUp(() async {
      // Clear SharedPreferences
      SharedPreferences.setMockInitialValues({});
      
      methodCalls = [];
      
      // Mock method channel
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        const MethodChannel('com.example.shieldnet_app/app_monitor'),
        (MethodCall methodCall) async {
          methodCalls.add(methodCall);
          
          switch (methodCall.method) {
            case 'getCurrentForegroundApp':
              return 'com.zing.zalo';
            case 'setProtectedApps':
              return null;
            default:
              return null;
          }
        },
      );
      
      appMonitor = AppMonitor();
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        const MethodChannel('com.example.shieldnet_app/app_monitor'),
        null,
      );
      appMonitor.dispose();
    });

    group('initialization', () {
      test('initialize sets up protected app manager and gets current app', () async {
        final result = await appMonitor.initialize();
        
        expect(result, isTrue);
        expect(appMonitor.protectedAppManager, isNotNull);
        expect(appMonitor.protectedApps, isNotEmpty);
        
        // Should call getCurrentForegroundApp
        expect(methodCalls.any((call) => call.method == 'getCurrentForegroundApp'), isTrue);
      });

      test('initialize handles errors gracefully', () async {
        // Mock method channel to throw error during initialization
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
          const MethodChannel('com.example.shieldnet_app/app_monitor'),
          (MethodCall methodCall) async {
            throw PlatformException(code: 'ERROR', message: 'Test error');
          },
        );
        
        // Also mock SharedPreferences to fail
        SharedPreferences.setMockInitialValues({});
        
        final result = await appMonitor.initialize();
        
        // Should still succeed because ProtectedAppManager can initialize with defaults
        expect(result, isTrue);
      });
    });

    group('foreground app detection', () {
      test('getCurrentForegroundApp calls native method', () async {
        await appMonitor.initialize();
        
        final result = await appMonitor.getCurrentForegroundApp();
        
        expect(result, equals('com.zing.zalo'));
        expect(methodCalls.any((call) => call.method == 'getCurrentForegroundApp'), isTrue);
      });

      test('getCurrentForegroundApp handles platform exception', () async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
          const MethodChannel('com.example.shieldnet_app/app_monitor'),
          (MethodCall methodCall) async {
            if (methodCall.method == 'getCurrentForegroundApp') {
              throw PlatformException(code: 'ERROR', message: 'Test error');
            }
            return null;
          },
        );
        
        final result = await appMonitor.getCurrentForegroundApp();
        
        expect(result, isNull);
      });

      test('getCurrentForegroundApp handles timeout', () async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
          const MethodChannel('com.example.shieldnet_app/app_monitor'),
          (MethodCall methodCall) async {
            if (methodCall.method == 'getCurrentForegroundApp') {
              await Future.delayed(const Duration(seconds: 10));
              return 'com.test.app';
            }
            return null;
          },
        );
        
        final result = await appMonitor.getCurrentForegroundApp();
        
        expect(result, isNull);
      });
    });

    group('protected app management', () {
      test('isProtectedApp returns correct result for protected apps', () async {
        await appMonitor.initialize();
        
        // Test with default protected app
        expect(appMonitor.isProtectedApp('com.zing.zalo'), isTrue);
        expect(appMonitor.isProtectedApp('com.facebook.katana'), isTrue);
        
        // Test with non-protected app
        expect(appMonitor.isProtectedApp('com.unknown.app'), isFalse);
      });

      test('addProtectedApp adds app and syncs with native', () async {
        await appMonitor.initialize();
        
        final result = await appMonitor.addProtectedApp(
          'com.test.app',
          displayName: 'Test App',
        );
        
        expect(result, isTrue);
        expect(appMonitor.isProtectedApp('com.test.app'), isTrue);
        
        // Should sync with native
        expect(methodCalls.any((call) => call.method == 'setProtectedApps'), isTrue);
      });

      test('removeProtectedApp removes app and syncs with native', () async {
        await appMonitor.initialize();
        
        // First add an app
        await appMonitor.addProtectedApp('com.test.app');
        expect(appMonitor.isProtectedApp('com.test.app'), isTrue);
        
        // Clear method calls
        methodCalls.clear();
        
        // Remove the app
        final result = await appMonitor.removeProtectedApp('com.test.app');
        
        expect(result, isTrue);
        expect(appMonitor.isProtectedApp('com.test.app'), isFalse);
        
        // Should sync with native
        expect(methodCalls.any((call) => call.method == 'setProtectedApps'), isTrue);
      });

      test('setProtectedApps updates complete list', () async {
        await appMonitor.initialize();
        
        final newApps = ['com.app1.test', 'com.app2.test'];
        final result = await appMonitor.setProtectedApps(newApps);
        
        expect(result, isTrue);
        
        // Should sync with native
        expect(methodCalls.any((call) => call.method == 'setProtectedApps'), isTrue);
      });

      test('setAppEnabled enables/disables app', () async {
        await appMonitor.initialize();
        
        // Add a test app
        await appMonitor.addProtectedApp('com.test.app');
        expect(appMonitor.isProtectedApp('com.test.app'), isTrue);
        
        // Clear method calls
        methodCalls.clear();
        
        // Disable the app
        final result = await appMonitor.setAppEnabled('com.test.app', false);
        
        expect(result, isTrue);
        expect(appMonitor.isProtectedApp('com.test.app'), isFalse);
        
        // Should sync with native
        expect(methodCalls.any((call) => call.method == 'setProtectedApps'), isTrue);
      });
    });

    group('monitoring', () {
      test('startMonitoring begins periodic monitoring', () async {
        await appMonitor.initialize();
        
        final result = await appMonitor.startMonitoring();
        
        expect(result, isTrue);
        expect(appMonitor.isMonitoring, isTrue);
      });

      test('stopMonitoring stops periodic monitoring', () async {
        await appMonitor.initialize();
        await appMonitor.startMonitoring();
        
        await appMonitor.stopMonitoring();
        
        expect(appMonitor.isMonitoring, isFalse);
      });

      test('shouldShowBubble returns correct result', () async {
        await appMonitor.initialize();
        
        // Mock current foreground app to be a protected app
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
          const MethodChannel('com.example.shieldnet_app/app_monitor'),
          (MethodCall methodCall) async {
            if (methodCall.method == 'getCurrentForegroundApp') {
              return 'com.zing.zalo';
            }
            return null;
          },
        );
        
        // Update current foreground app
        await appMonitor.getCurrentForegroundApp();
        
        expect(appMonitor.shouldShowBubble(), isTrue);
      });

      test('app change stream emits events', () async {
        await appMonitor.initialize();
        
        final streamEvents = <String>[];
        final subscription = appMonitor.appChangeStream.listen(streamEvents.add);
        
        // Simulate app change by updating current app
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
          const MethodChannel('com.example.shieldnet_app/app_monitor'),
          (MethodCall methodCall) async {
            if (methodCall.method == 'getCurrentForegroundApp') {
              return 'com.facebook.katana';
            }
            return null;
          },
        );
        
        // Start monitoring to trigger periodic checks
        await appMonitor.startMonitoring();
        
        // Wait for periodic check
        await Future.delayed(const Duration(milliseconds: 2100));
        
        await subscription.cancel();
        
        // Should have received app change event
        expect(streamEvents, isNotEmpty);
      });
    });

    group('error handling', () {
      test('handles uninitialized protected app manager', () async {
        // Don't initialize
        final result = await appMonitor.addProtectedApp('com.test.app');
        
        expect(result, isFalse);
      });

      test('handles method channel errors gracefully', () async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
          const MethodChannel('com.example.shieldnet_app/app_monitor'),
          (MethodCall methodCall) async {
            throw PlatformException(code: 'ERROR', message: 'Test error');
          },
        );
        
        await appMonitor.initialize();
        
        final result = await appMonitor.getCurrentForegroundApp();
        expect(result, isNull);
      });
    });
  });
}