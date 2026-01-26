import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shieldnet_app/core/services/protected_app_manager.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  
  group('ProtectedAppManager', () {
    late ProtectedAppManager manager;

    setUp(() async {
      // Clear SharedPreferences
      SharedPreferences.setMockInitialValues({});
      manager = ProtectedAppManager();
    });

    tearDown(() {
      manager.dispose();
    });

    group('initialization', () {
      test('initialize loads default configurations', () async {
        final result = await manager.initialize();
        
        expect(result, isTrue);
        expect(manager.isInitialized, isTrue);
        expect(manager.configs, isNotEmpty);
        expect(manager.enabledConfigs, isNotEmpty);
        
        // Should have default protected apps
        expect(manager.isProtectedApp('com.zing.zalo'), isTrue);
        expect(manager.isProtectedApp('com.facebook.katana'), isTrue);
      });

      test('initialize loads saved configurations', () async {
        // Pre-populate SharedPreferences with custom config
        final customConfigs = [
          {
            'packageName': 'com.custom.app',
            'displayName': 'Custom App',
            'isEnabled': true,
            'addedAt': DateTime.now().toIso8601String(),
          }
        ];
        
        SharedPreferences.setMockInitialValues({
          'protected_app_configs': jsonEncode(customConfigs),
        });
        
        final result = await manager.initialize();
        
        expect(result, isTrue);
        expect(manager.configs.length, equals(1));
        expect(manager.isProtectedApp('com.custom.app'), isTrue);
      });

      test('initialize handles corrupted data gracefully', () async {
        // Set invalid JSON data
        SharedPreferences.setMockInitialValues({
          'protected_app_configs': 'invalid json',
        });
        
        final result = await manager.initialize();
        
        expect(result, isTrue);
        expect(manager.configs, isNotEmpty); // Should fall back to defaults
      });
    });

    group('protected app management', () {
      setUp(() async {
        await manager.initialize();
      });

      test('isProtectedApp returns correct result', () {
        expect(manager.isProtectedApp('com.zing.zalo'), isTrue);
        expect(manager.isProtectedApp('com.unknown.app'), isFalse);
      });

      test('getAppConfig returns correct configuration', () {
        final config = manager.getAppConfig('com.zing.zalo');
        
        expect(config, isNotNull);
        expect(config!.packageName, equals('com.zing.zalo'));
        expect(config.displayName, equals('Zalo'));
        expect(config.isEnabled, isTrue);
      });

      test('getAppConfig returns null for non-existent app', () {
        final config = manager.getAppConfig('com.unknown.app');
        
        expect(config, isNull);
      });

      test('addProtectedApp adds new app successfully', () async {
        final result = await manager.addProtectedApp(
          packageName: 'com.test.app',
          displayName: 'Test App',
        );
        
        expect(result, isTrue);
        expect(manager.isProtectedApp('com.test.app'), isTrue);
        
        final config = manager.getAppConfig('com.test.app');
        expect(config!.displayName, equals('Test App'));
        expect(config.isEnabled, isTrue);
      });

      test('addProtectedApp fails for duplicate package', () async {
        final result = await manager.addProtectedApp(
          packageName: 'com.zing.zalo', // Already exists
          displayName: 'Duplicate Zalo',
        );
        
        expect(result, isFalse);
      });

      test('updateProtectedApp updates existing app', () async {
        final result = await manager.updateProtectedApp(
          packageName: 'com.zing.zalo',
          displayName: 'Updated Zalo',
          isEnabled: false,
        );
        
        expect(result, isTrue);
        
        final config = manager.getAppConfig('com.zing.zalo');
        expect(config!.displayName, equals('Updated Zalo'));
        expect(config.isEnabled, isFalse);
        expect(config.lastUpdated, isNotNull);
      });

      test('updateProtectedApp fails for non-existent app', () async {
        final result = await manager.updateProtectedApp(
          packageName: 'com.unknown.app',
          displayName: 'Unknown App',
        );
        
        expect(result, isFalse);
      });

      test('removeProtectedApp removes existing app', () async {
        final result = await manager.removeProtectedApp('com.zing.zalo');
        
        expect(result, isTrue);
        expect(manager.isProtectedApp('com.zing.zalo'), isFalse);
        expect(manager.getAppConfig('com.zing.zalo'), isNull);
      });

      test('removeProtectedApp fails for non-existent app', () async {
        final result = await manager.removeProtectedApp('com.unknown.app');
        
        expect(result, isFalse);
      });

      test('setAppEnabled updates app enabled state', () async {
        expect(manager.isProtectedApp('com.zing.zalo'), isTrue);
        
        final result = await manager.setAppEnabled('com.zing.zalo', false);
        
        expect(result, isTrue);
        expect(manager.isProtectedApp('com.zing.zalo'), isFalse);
        
        final config = manager.getAppConfig('com.zing.zalo');
        expect(config!.isEnabled, isFalse);
      });
    });

    group('bulk operations', () {
      setUp(() async {
        await manager.initialize();
      });

      test('enableAllApps enables all apps', () async {
        // First disable some apps
        await manager.setAppEnabled('com.zing.zalo', false);
        await manager.setAppEnabled('com.facebook.katana', false);
        
        expect(manager.enabledConfigs.length, lessThan(manager.configs.length));
        
        final result = await manager.enableAllApps();
        
        expect(result, isTrue);
        expect(manager.enabledConfigs.length, equals(manager.configs.length));
      });

      test('disableAllApps disables all apps', () async {
        expect(manager.enabledConfigs, isNotEmpty);
        
        final result = await manager.disableAllApps();
        
        expect(result, isTrue);
        expect(manager.enabledConfigs, isEmpty);
      });

      test('resetToDefaults restores default configurations', () async {
        // Add custom app
        await manager.addProtectedApp(
          packageName: 'com.custom.app',
          displayName: 'Custom App',
        );
        
        expect(manager.configs.any((c) => c.packageName == 'com.custom.app'), isTrue);
        
        final result = await manager.resetToDefaults();
        
        expect(result, isTrue);
        expect(manager.configs.any((c) => c.packageName == 'com.custom.app'), isFalse);
        expect(manager.isProtectedApp('com.zing.zalo'), isTrue); // Default should be restored
      });

      test('importFromPackageNames adds new apps', () async {
        final packageNames = ['com.new.app1', 'com.new.app2', 'com.zing.zalo']; // Include existing
        
        final initialCount = manager.configs.length;
        final result = await manager.importFromPackageNames(packageNames);
        
        expect(result, isTrue);
        expect(manager.configs.length, equals(initialCount + 2)); // Only 2 new apps added
        expect(manager.isProtectedApp('com.new.app1'), isTrue);
        expect(manager.isProtectedApp('com.new.app2'), isTrue);
      });
    });

    group('statistics and utilities', () {
      setUp(() async {
        await manager.initialize();
      });

      test('getStatistics returns correct counts', () {
        final stats = manager.getStatistics();
        
        expect(stats['total'], equals(manager.configs.length));
        expect(stats['enabled'], equals(manager.enabledConfigs.length));
        expect(stats['disabled'], equals(manager.configs.length - manager.enabledConfigs.length));
      });

      test('enabledPackageNames returns correct list', () {
        final packageNames = manager.enabledPackageNames;
        
        expect(packageNames, isNotEmpty);
        expect(packageNames, contains('com.zing.zalo'));
        expect(packageNames, contains('com.facebook.katana'));
      });

      test('configs is unmodifiable but enabledConfigs is a new list', () async {
        await manager.initialize();
        
        final configs = manager.configs;
        final enabledConfigs = manager.enabledConfigs;
        
        expect(() => configs.add(ProtectedAppConfig(
          packageName: 'test',
          displayName: 'test',
          isEnabled: true,
          addedAt: DateTime.utc(2024, 1, 1),
        )), throwsUnsupportedError);
        
        // enabledConfigs returns a new list each time, so it can be modified
        // but it won't affect the original data
        enabledConfigs.clear();
        expect(manager.enabledConfigs.length, greaterThan(0)); // Original data unchanged
      });
    });

    group('ProtectedAppConfig model', () {
      test('fromJson creates correct instance', () {
        final json = {
          'packageName': 'com.test.app',
          'displayName': 'Test App',
          'isEnabled': true,
          'addedAt': '2024-01-01T00:00:00.000Z',
          'lastUpdated': '2024-01-02T00:00:00.000Z',
        };
        
        final config = ProtectedAppConfig.fromJson(json);
        
        expect(config.packageName, equals('com.test.app'));
        expect(config.displayName, equals('Test App'));
        expect(config.isEnabled, isTrue);
        expect(config.addedAt, equals(DateTime.parse('2024-01-01T00:00:00.000Z')));
        expect(config.lastUpdated, equals(DateTime.parse('2024-01-02T00:00:00.000Z')));
      });

      test('toJson creates correct map', () {
        final config = ProtectedAppConfig(
          packageName: 'com.test.app',
          displayName: 'Test App',
          isEnabled: true,
          addedAt: DateTime.parse('2024-01-01T00:00:00.000Z'),
          lastUpdated: DateTime.parse('2024-01-02T00:00:00.000Z'),
        );
        
        final json = config.toJson();
        
        expect(json['packageName'], equals('com.test.app'));
        expect(json['displayName'], equals('Test App'));
        expect(json['isEnabled'], isTrue);
        expect(json['addedAt'], equals('2024-01-01T00:00:00.000Z'));
        expect(json['lastUpdated'], equals('2024-01-02T00:00:00.000Z'));
      });

      test('copyWith creates updated instance', () {
        final original = ProtectedAppConfig(
          packageName: 'com.test.app',
          displayName: 'Test App',
          isEnabled: true,
          addedAt: DateTime.parse('2024-01-01T00:00:00.000Z'),
        );
        
        final updated = original.copyWith(
          displayName: 'Updated App',
          isEnabled: false,
        );
        
        expect(updated.packageName, equals(original.packageName));
        expect(updated.displayName, equals('Updated App'));
        expect(updated.isEnabled, isFalse);
        expect(updated.addedAt, equals(original.addedAt));
      });

      test('equality works correctly', () {
        final config1 = ProtectedAppConfig(
          packageName: 'com.test.app',
          displayName: 'Test App',
          isEnabled: true,
          addedAt: DateTime.now(),
        );
        
        final config2 = ProtectedAppConfig(
          packageName: 'com.test.app',
          displayName: 'Different Name',
          isEnabled: false,
          addedAt: DateTime.now(),
        );
        
        final config3 = ProtectedAppConfig(
          packageName: 'com.other.app',
          displayName: 'Test App',
          isEnabled: true,
          addedAt: DateTime.now(),
        );
        
        expect(config1, equals(config2)); // Same package name
        expect(config1, isNot(equals(config3))); // Different package name
        expect(config1.hashCode, equals(config2.hashCode));
      });
    });
  });
}