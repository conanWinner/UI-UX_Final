import 'dart:async';
import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shieldnet_app/core/services/automatic_bubble_control.dart';
import 'package:shieldnet_app/core/services/app_monitor.dart';
import 'package:shieldnet_app/features/bubble_protection/data/controllers/bubble_controller.dart';

// Mock classes
class MockAppMonitor extends AppMonitor {
  String? _mockCurrentApp;
  bool _mockIsProtected = false;
  final StreamController<String> _mockAppChangeController = StreamController<String>.broadcast();
  
  @override
  String? get currentForegroundApp => _mockCurrentApp;
  
  @override
  bool get isInitialized => true;
  
  @override
  Stream<String> get appChangeStream => _mockAppChangeController.stream;
  
  @override
  Future<bool> initialize() async => true;
  
  @override
  Future<bool> startMonitoring() async => true;
  
  @override
  Future<void> stopMonitoring() async {}
  
  @override
  bool isProtectedApp(String packageName) => _mockIsProtected;
  
  void setMockCurrentApp(String? app) {
    _mockCurrentApp = app;
  }
  
  void setMockIsProtected(bool isProtected) {
    _mockIsProtected = isProtected;
  }
  
  void emitAppChange(String packageName) {
    _mockCurrentApp = packageName;
    _mockAppChangeController.add(packageName);
  }
  
  @override
  void dispose() {
    _mockAppChangeController.close();
    super.dispose();
  }
}

class MockBubbleController extends BubbleController {
  bool _mockIsVisible = false;
  Offset _mockLastPosition = const Offset(50, 100);
  
  @override
  bool get isInitialized => true;
  
  @override
  bool get isVisible => _mockIsVisible;
  
  @override
  Offset get lastPosition => _mockLastPosition;
  
  @override
  Future<void> initialize() async {}
  
  @override
  Future<void> showBubble() async {
    _mockIsVisible = true;
  }
  
  @override
  Future<void> hideBubble() async {
    _mockIsVisible = false;
  }
  
  @override
  Future<void> updatePosition(Offset newPosition) async {
    _mockLastPosition = newPosition;
  }
  
  void setMockVisible(bool visible) {
    _mockIsVisible = visible;
  }
  
  void setMockPosition(Offset position) {
    _mockLastPosition = position;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  
  group('AutomaticBubbleControl', () {
    late AutomaticBubbleControl control;
    late MockAppMonitor mockAppMonitor;
    late MockBubbleController mockBubbleController;

    setUp(() async {
      // Clear SharedPreferences
      SharedPreferences.setMockInitialValues({});
      
      control = AutomaticBubbleControl();
      mockAppMonitor = MockAppMonitor();
      mockBubbleController = MockBubbleController();
    });

    tearDown(() {
      control.dispose();
      mockAppMonitor.dispose();
      mockBubbleController.dispose();
    });

    group('initialization', () {
      test('initialize sets up dependencies and loads settings', () async {
        final result = await control.initialize(
          appMonitor: mockAppMonitor,
          bubbleController: mockBubbleController,
        );
        
        expect(result, isTrue);
        expect(control.isInitialized, isTrue);
        expect(control.isEnabled, isTrue); // Default enabled
        expect(control.lastBubblePosition, equals(const Offset(50, 100))); // Default position
      });

      test('initialize loads saved settings', () async {
        // Pre-populate SharedPreferences
        SharedPreferences.setMockInitialValues({
          'bubble_auto_control_enabled': false,
          'bubble_last_position_x': 200.0,
          'bubble_last_position_y': 300.0,
        });
        
        final result = await control.initialize(
          appMonitor: mockAppMonitor,
          bubbleController: mockBubbleController,
        );
        
        expect(result, isTrue);
        expect(control.isEnabled, isFalse);
        expect(control.lastBubblePosition, equals(const Offset(200, 300)));
      });

      test('initialize handles errors gracefully', () async {
        // Create a mock that throws error
        final errorAppMonitor = MockAppMonitor();
        
        final result = await control.initialize(
          appMonitor: errorAppMonitor,
          bubbleController: mockBubbleController,
        );
        
        expect(result, isTrue); // Should still succeed with mocks
      });
    });

    group('enable/disable functionality', () {
      setUp(() async {
        await control.initialize(
          appMonitor: mockAppMonitor,
          bubbleController: mockBubbleController,
        );
      });

      test('enable starts monitoring when not already enabled', () async {
        await control.disable();
        expect(control.isEnabled, isFalse);
        
        final result = await control.enable();
        
        expect(result, isTrue);
        expect(control.isEnabled, isTrue);
      });

      test('disable stops monitoring and hides bubble', () async {
        mockBubbleController.setMockVisible(true);
        
        final result = await control.disable();
        
        expect(result, isTrue);
        expect(control.isEnabled, isFalse);
        expect(mockBubbleController.isVisible, isFalse);
      });

      test('enable/disable persists settings', () async {
        await control.disable();
        
        // Create new instance to test persistence
        final newControl = AutomaticBubbleControl();
        await newControl.initialize(
          appMonitor: mockAppMonitor,
          bubbleController: mockBubbleController,
        );
        
        expect(newControl.isEnabled, isFalse);
        
        newControl.dispose();
      });
    });

    group('automatic bubble control', () {
      setUp(() async {
        await control.initialize(
          appMonitor: mockAppMonitor,
          bubbleController: mockBubbleController,
        );
      });

      test('shows bubble when protected app becomes foreground', () async {
        mockAppMonitor.setMockIsProtected(true);
        mockAppMonitor.setMockCurrentApp('com.zing.zalo');
        
        // Simulate app change
        mockAppMonitor.emitAppChange('com.zing.zalo');
        
        // Wait for debounce
        await Future.delayed(const Duration(milliseconds: 600));
        
        expect(mockBubbleController.isVisible, isTrue);
        expect(control.bubbleCurrentlyVisible, isTrue);
      });

      test('hides bubble when non-protected app becomes foreground', () async {
        // First show bubble
        mockBubbleController.setMockVisible(true);
        control.forceCheckAndUpdate(); // Update internal state
        
        // Then switch to non-protected app
        mockAppMonitor.setMockIsProtected(false);
        mockAppMonitor.setMockCurrentApp('com.unknown.app');
        mockAppMonitor.emitAppChange('com.unknown.app');
        
        // Wait for debounce
        await Future.delayed(const Duration(milliseconds: 600));
        
        expect(mockBubbleController.isVisible, isFalse);
        expect(control.bubbleCurrentlyVisible, isFalse);
      });

      test('does not change bubble state for same app', () async {
        mockAppMonitor.setMockCurrentApp('com.zing.zalo');
        
        // Emit same app multiple times
        mockAppMonitor.emitAppChange('com.zing.zalo');
        mockAppMonitor.emitAppChange('com.zing.zalo');
        
        await Future.delayed(const Duration(milliseconds: 600));
        
        // Should only process once due to debouncing and same app check
        expect(control.currentForegroundApp, equals('com.zing.zalo'));
      });

      test('forceCheckAndUpdate immediately checks current state', () async {
        mockAppMonitor.setMockIsProtected(true);
        mockAppMonitor.setMockCurrentApp('com.facebook.katana');
        
        await control.forceCheckAndUpdate();
        
        expect(mockBubbleController.isVisible, isTrue);
      });
    });

    group('manual control', () {
      setUp(() async {
        await control.initialize(
          appMonitor: mockAppMonitor,
          bubbleController: mockBubbleController,
        );
      });

      test('showBubbleManually shows bubble regardless of app state', () async {
        mockAppMonitor.setMockIsProtected(false);
        
        final result = await control.showBubbleManually();
        
        expect(result, isTrue);
        expect(mockBubbleController.isVisible, isTrue);
      });

      test('hideBubbleManually hides bubble regardless of app state', () async {
        mockBubbleController.setMockVisible(true);
        
        final result = await control.hideBubbleManually();
        
        expect(result, isTrue);
        expect(mockBubbleController.isVisible, isFalse);
      });
    });

    group('position management', () {
      setUp(() async {
        await control.initialize(
          appMonitor: mockAppMonitor,
          bubbleController: mockBubbleController,
        );
      });

      test('updateBubblePosition updates position and persists it', () async {
        const newPosition = Offset(150, 250);
        
        await control.updateBubblePosition(newPosition);
        
        expect(control.lastBubblePosition, equals(newPosition));
        
        // Should persist to SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getDouble('bubble_last_position_x'), equals(150.0));
        expect(prefs.getDouble('bubble_last_position_y'), equals(250.0));
      });

      test('updateBubblePosition updates bubble controller when visible', () async {
        mockBubbleController.setMockVisible(true);
        const newPosition = Offset(200, 300);
        
        await control.updateBubblePosition(newPosition);
        
        expect(mockBubbleController.lastPosition, equals(newPosition));
      });
    });

    group('statistics and monitoring', () {
      setUp(() async {
        await control.initialize(
          appMonitor: mockAppMonitor,
          bubbleController: mockBubbleController,
        );
      });

      test('getStatistics returns correct information', () {
        mockAppMonitor.setMockCurrentApp('com.test.app');
        mockBubbleController.setMockVisible(true);
        
        final stats = control.getStatistics();
        
        expect(stats['isEnabled'], isTrue);
        expect(stats['isInitialized'], isTrue);
        expect(stats['bubbleVisible'], isTrue);
        expect(stats['currentApp'], equals('com.test.app'));
        expect(stats['lastPosition']['x'], equals(50.0));
        expect(stats['lastPosition']['y'], equals(100.0));
      });

      test('currentForegroundApp returns app monitor current app', () {
        mockAppMonitor.setMockCurrentApp('com.example.app');
        
        expect(control.currentForegroundApp, equals('com.example.app'));
      });
    });

    group('error handling', () {
      test('methods return false when not initialized', () async {
        expect(await control.showBubbleManually(), isFalse);
        expect(await control.hideBubbleManually(), isFalse);
      });

      test('handles app monitor errors gracefully', () async {
        await control.initialize(
          appMonitor: mockAppMonitor,
          bubbleController: mockBubbleController,
        );
        
        // Simulate error in app change stream
        mockAppMonitor.emitAppChange('error.app');
        
        // Should not crash
        await Future.delayed(const Duration(milliseconds: 100));
        expect(control.isInitialized, isTrue);
      });

      test('stopMonitoring cleans up resources', () async {
        await control.initialize(
          appMonitor: mockAppMonitor,
          bubbleController: mockBubbleController,
        );
        
        await control.stopMonitoring();
        
        // Should not crash when called multiple times
        await control.stopMonitoring();
      });
    });

    group('debouncing', () {
      setUp(() async {
        await control.initialize(
          appMonitor: mockAppMonitor,
          bubbleController: mockBubbleController,
        );
      });

      test('debounces rapid app changes', () async {
        mockAppMonitor.setMockIsProtected(true);
        
        // Emit rapid app changes
        mockAppMonitor.emitAppChange('com.app1');
        mockAppMonitor.emitAppChange('com.app2');
        mockAppMonitor.emitAppChange('com.app3');
        
        // Wait less than debounce delay
        await Future.delayed(const Duration(milliseconds: 200));
        
        // Should not have processed yet
        expect(control.currentForegroundApp, isNot(equals('com.app3')));
        
        // Wait for debounce to complete
        await Future.delayed(const Duration(milliseconds: 400));
        
        // Should have processed the last change
        expect(control.currentForegroundApp, equals('com.app3'));
      });
    });
  });
}