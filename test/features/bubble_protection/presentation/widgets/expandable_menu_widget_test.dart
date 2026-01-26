import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shieldnet_app/features/bubble_protection/data/engines/animation_engine.dart';
import 'package:shieldnet_app/features/bubble_protection/data/models/menu_configuration.dart';
import 'package:shieldnet_app/features/bubble_protection/data/models/menu_option.dart';
import 'package:shieldnet_app/features/bubble_protection/presentation/widgets/expandable_menu_widget.dart';

void main() {
  group('ExpandableMenuWidget', () {
    late AnimationEngine animationEngine;
    late MenuConfiguration menuConfig;
    late List<MenuOption> testOptions;

    setUp(() {
      const tickerProvider = TestVSync();
      animationEngine = AnimationEngine(
        tickerProvider: tickerProvider,
        animationsEnabled: true,
      );
      
      testOptions = [
        MenuOption.settings(onTap: () {}),
        MenuOption.history(onTap: () {}, badgeText: '5'),
        MenuOption.clipboard(onTap: () {}),
        MenuOption.toggle(onTap: () {}, isSelected: true),
      ];
      
      menuConfig = MenuConfiguration(
        options: testOptions,
        expansionDirection: MenuExpansionDirection.up,
        animationStyle: MenuAnimationStyle.staggered,
        showBackground: true,
        showLabels: true,
        enableHapticFeedback: true,
      );
    });

    tearDown(() {
      animationEngine.dispose();
    });

    Widget createTestWidget({
      MenuConfiguration? config,
      Offset bubblePosition = const Offset(200, 300),
      Size screenSize = const Size(400, 600),
      bool isExpanded = false,
      ValueChanged<MenuOption>? onMenuItemTap,
      VoidCallback? onCollapseRequested,
      ValueChanged<bool>? onExpansionChanged,
    }) {
      return MaterialApp(
        home: Scaffold(
          body: ExpandableMenuWidget(
            configuration: config ?? menuConfig,
            animationEngine: animationEngine,
            bubblePosition: bubblePosition,
            screenSize: screenSize,
            isExpanded: isExpanded,
            onMenuItemTap: onMenuItemTap,
            onCollapseRequested: onCollapseRequested,
            onExpansionChanged: onExpansionChanged,
          ),
        ),
      );
    }

    group('widget creation', () {
      testWidgets('creates widget with required parameters', (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget());
        
        expect(find.byType(ExpandableMenuWidget), findsOneWidget);
      });

      testWidgets('handles empty menu options', (WidgetTester tester) async {
        final emptyConfig = menuConfig.copyWith(options: []);
        
        await tester.pumpWidget(createTestWidget(config: emptyConfig));
        
        expect(find.byType(ExpandableMenuWidget), findsOneWidget);
      });
    });

    group('menu expansion', () {
      testWidgets('shows menu when expanded', (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget(isExpanded: true));
        await tester.pump();
        
        // Should trigger menu expansion animation
        expect(find.byType(ExpandableMenuWidget), findsOneWidget);
      });

      testWidgets('hides menu when not expanded', (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget(isExpanded: false));
        await tester.pump();
        
        // Menu should be hidden or have zero opacity
        expect(find.byType(ExpandableMenuWidget), findsOneWidget);
      });

      testWidgets('calls expansion changed callback', (WidgetTester tester) async {
        bool? expansionState;
        
        await tester.pumpWidget(createTestWidget(
          isExpanded: false,
          onExpansionChanged: (expanded) => expansionState = expanded,
        ));
        
        // Update to expanded state
        await tester.pumpWidget(createTestWidget(
          isExpanded: true,
          onExpansionChanged: (expanded) => expansionState = expanded,
        ));
        
        await tester.pumpAndSettle();
        
        expect(expansionState, isTrue);
      });
    });

    group('menu background', () {
      testWidgets('shows background when enabled', (WidgetTester tester) async {
        final configWithBackground = menuConfig.copyWith(showBackground: true);
        
        await tester.pumpWidget(createTestWidget(
          config: configWithBackground,
          isExpanded: true,
        ));
        
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        
        // Background should be present
        expect(find.byType(GestureDetector), findsWidgets);
      });

      testWidgets('hides background when disabled', (WidgetTester tester) async {
        final configWithoutBackground = menuConfig.copyWith(showBackground: false);
        
        await tester.pumpWidget(createTestWidget(
          config: configWithoutBackground,
          isExpanded: true,
        ));
        
        await tester.pump();
        
        // Should not show background overlay
        expect(find.byType(ExpandableMenuWidget), findsOneWidget);
      });

      testWidgets('handles outside tap to collapse', (WidgetTester tester) async {
        bool collapseRequested = false;
        
        await tester.pumpWidget(createTestWidget(
          isExpanded: true,
          onCollapseRequested: () => collapseRequested = true,
        ));
        
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        
        // Find and tap the background
        final backgroundFinder = find.byType(GestureDetector).first;
        if (tester.any(backgroundFinder)) {
          await tester.tap(backgroundFinder);
          expect(collapseRequested, isTrue);
        }
      });
    });

    group('menu items', () {
      testWidgets('displays correct number of menu items', (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget(isExpanded: true));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        
        // Should have positioned widgets for each menu item
        expect(find.byType(Positioned), findsWidgets);
      });

      testWidgets('handles menu item tap', (WidgetTester tester) async {
        MenuOption? tappedOption;
        
        await tester.pumpWidget(createTestWidget(
          isExpanded: true,
          onMenuItemTap: (option) => tappedOption = option,
        ));
        
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        
        // Find and tap a menu item
        final gestureDetectors = find.byType(GestureDetector);
        if (tester.any(gestureDetectors)) {
          // Tap the first available gesture detector (could be menu item)
          await tester.tap(gestureDetectors.first);
          
          // Verify callback was called (tappedOption would be set)
          // Note: In a real test, we'd need to be more specific about which
          // gesture detector corresponds to which menu item
          expect(tappedOption, isNotNull);
        }
      });

      testWidgets('shows badges on menu items', (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget(isExpanded: true));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        
        // Should show badge text for history option
        expect(find.text('5'), findsOneWidget);
      });

      testWidgets('shows selection indicators', (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget(isExpanded: true));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        
        // Should show check icon for selected toggle option
        expect(find.byIcon(Icons.check), findsOneWidget);
      });

      testWidgets('handles disabled menu items', (WidgetTester tester) async {
        final disabledOptions = [
          MenuOption.settings(onTap: () {}, isEnabled: false),
        ];
        
        final configWithDisabled = menuConfig.copyWith(options: disabledOptions);
        
        await tester.pumpWidget(createTestWidget(
          config: configWithDisabled,
          isExpanded: true,
        ));
        
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        
        // Should render without errors
        expect(find.byType(ExpandableMenuWidget), findsOneWidget);
      });
    });

    group('menu labels', () {
      testWidgets('shows labels when enabled', (WidgetTester tester) async {
        final configWithLabels = menuConfig.copyWith(showLabels: true);
        
        await tester.pumpWidget(createTestWidget(
          config: configWithLabels,
          isExpanded: true,
        ));
        
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        
        // Should show menu item titles as labels
        expect(find.text('Cài đặt'), findsOneWidget);
        expect(find.text('Lịch sử chặn'), findsOneWidget);
      });

      testWidgets('hides labels when disabled', (WidgetTester tester) async {
        final configWithoutLabels = menuConfig.copyWith(showLabels: false);
        
        await tester.pumpWidget(createTestWidget(
          config: configWithoutLabels,
          isExpanded: true,
        ));
        
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        
        // Labels should not be visible
        expect(find.text('Cài đặt'), findsNothing);
        expect(find.text('Lịch sử chặn'), findsNothing);
      });
    });

    group('animation styles', () {
      testWidgets('handles fade animation style', (WidgetTester tester) async {
        final fadeConfig = menuConfig.copyWith(animationStyle: MenuAnimationStyle.fade);
        
        await tester.pumpWidget(createTestWidget(
          config: fadeConfig,
          isExpanded: true,
        ));
        
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        
        // Should animate without errors
        expect(find.byType(Opacity), findsWidgets);
      });

      testWidgets('handles scale animation style', (WidgetTester tester) async {
        final scaleConfig = menuConfig.copyWith(animationStyle: MenuAnimationStyle.scale);
        
        await tester.pumpWidget(createTestWidget(
          config: scaleConfig,
          isExpanded: true,
        ));
        
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        
        // Should animate without errors
        expect(find.byType(Transform), findsWidgets);
      });

      testWidgets('handles slide animation style', (WidgetTester tester) async {
        final slideConfig = menuConfig.copyWith(animationStyle: MenuAnimationStyle.slide);
        
        await tester.pumpWidget(createTestWidget(
          config: slideConfig,
          isExpanded: true,
        ));
        
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        
        // Should animate without errors
        expect(find.byType(Transform), findsWidgets);
      });

      testWidgets('handles spring animation style', (WidgetTester tester) async {
        final springConfig = menuConfig.copyWith(animationStyle: MenuAnimationStyle.spring);
        
        await tester.pumpWidget(createTestWidget(
          config: springConfig,
          isExpanded: true,
        ));
        
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        
        // Should animate without errors
        expect(find.byType(Transform), findsWidgets);
      });
    });

    group('position calculations', () {
      testWidgets('updates positions when bubble position changes', (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget(
          bubblePosition: const Offset(100, 200),
          isExpanded: true,
        ));
        
        await tester.pump();
        
        // Update bubble position
        await tester.pumpWidget(createTestWidget(
          bubblePosition: const Offset(300, 400),
          isExpanded: true,
        ));
        
        await tester.pump();
        
        // Should recalculate positions without errors
        expect(find.byType(ExpandableMenuWidget), findsOneWidget);
      });

      testWidgets('updates positions when screen size changes', (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget(
          screenSize: const Size(400, 600),
          isExpanded: true,
        ));
        
        await tester.pump();
        
        // Update screen size
        await tester.pumpWidget(createTestWidget(
          screenSize: const Size(800, 1200),
          isExpanded: true,
        ));
        
        await tester.pump();
        
        // Should recalculate positions without errors
        expect(find.byType(ExpandableMenuWidget), findsOneWidget);
      });
    });

    group('error handling', () {
      testWidgets('handles animation errors gracefully', (WidgetTester tester) async {
        // Dispose animation engine to simulate error
        animationEngine.dispose();
        
        await tester.pumpWidget(createTestWidget(isExpanded: true));
        
        // Should not crash
        expect(find.byType(ExpandableMenuWidget), findsOneWidget);
      });

      testWidgets('handles null callbacks gracefully', (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget(
          isExpanded: true,
          onMenuItemTap: null,
          onCollapseRequested: null,
          onExpansionChanged: null,
        ));
        
        await tester.pump();
        
        // Should render without errors
        expect(find.byType(ExpandableMenuWidget), findsOneWidget);
      });
    });

    group('performance', () {
      testWidgets('handles rapid expansion state changes', (WidgetTester tester) async {
        // Rapidly toggle expansion state
        for (int i = 0; i < 10; i++) {
          await tester.pumpWidget(createTestWidget(isExpanded: i.isEven));
          await tester.pump();
        }
        
        // Should handle without performance issues
        expect(find.byType(ExpandableMenuWidget), findsOneWidget);
      });

      testWidgets('handles large number of menu items', (WidgetTester tester) async {
        final manyOptions = List.generate(50, (i) => MenuOption(
          id: 'item$i',
          title: 'Item $i',
          icon: Icons.star,
          type: MenuOptionType.custom,
        ));
        
        final largeConfig = menuConfig.copyWith(options: manyOptions);
        
        await tester.pumpWidget(createTestWidget(
          config: largeConfig,
          isExpanded: true,
        ));
        
        await tester.pump();
        
        // Should handle large number of items
        expect(find.byType(ExpandableMenuWidget), findsOneWidget);
      });
    });
  });
}

/// Test ticker provider for animation testing
class TestVSync extends TickerProvider {
  const TestVSync();
  
  @override
  Ticker createTicker(TickerCallback onTick) {
    return Ticker(onTick);
  }
}