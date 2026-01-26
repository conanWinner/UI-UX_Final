import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'menu_option.dart';

/// Enum representing different menu expansion directions
enum MenuExpansionDirection {
  /// Expand menu items upward from bubble
  up,
  
  /// Expand menu items downward from bubble
  down,
  
  /// Expand menu items to the left of bubble
  left,
  
  /// Expand menu items to the right of bubble
  right,
  
  /// Expand menu items in a circular pattern around bubble
  circular,
  
  /// Auto-determine direction based on bubble position
  auto,
}

/// Enum representing menu animation styles
enum MenuAnimationStyle {
  /// Simple fade in/out animation
  fade,
  
  /// Scale animation from bubble center
  scale,
  
  /// Slide animation in expansion direction
  slide,
  
  /// Staggered animation with delay between items
  staggered,
  
  /// Spring-based animation with bounce effect
  spring,
}

/// Configuration class for bubble menu appearance and behavior
class MenuConfiguration {
  /// List of menu options to display
  final List<MenuOption> options;
  
  /// Direction to expand the menu
  final MenuExpansionDirection expansionDirection;
  
  /// Animation style for menu expansion/collapse
  final MenuAnimationStyle animationStyle;
  
  /// Duration for menu expansion animation
  final Duration expansionDuration;
  
  /// Duration for menu collapse animation
  final Duration collapseDuration;
  
  /// Delay between staggered menu item animations
  final Duration staggerDelay;
  
  /// Distance between menu items
  final double itemSpacing;
  
  /// Size of individual menu items
  final double itemSize;
  
  /// Background color for menu overlay
  final Color backgroundColor;
  
  /// Opacity of menu background overlay
  final double backgroundOpacity;
  
  /// Whether to show background overlay behind menu
  final bool showBackground;
  
  /// Radius for menu item corners
  final double itemBorderRadius;
  
  /// Whether menu should auto-collapse when tapping outside
  final bool autoCollapseOnOutsideTap;
  
  /// Duration to auto-collapse menu if no interaction
  final Duration? autoCollapseTimeout;
  
  /// Maximum distance from bubble center for menu items
  final double maxExpansionRadius;
  
  /// Whether to show menu item labels
  final bool showLabels;
  
  /// Text style for menu item labels
  final TextStyle? labelTextStyle;
  
  /// Whether to enable haptic feedback on menu interactions
  final bool enableHapticFeedback;

  const MenuConfiguration({
    this.options = const [],
    this.expansionDirection = MenuExpansionDirection.auto,
    this.animationStyle = MenuAnimationStyle.staggered,
    this.expansionDuration = const Duration(milliseconds: 300),
    this.collapseDuration = const Duration(milliseconds: 200),
    this.staggerDelay = const Duration(milliseconds: 50),
    this.itemSpacing = 60.0,
    this.itemSize = 48.0,
    this.backgroundColor = const Color(0x80000000),
    this.backgroundOpacity = 0.5,
    this.showBackground = true,
    this.itemBorderRadius = 24.0,
    this.autoCollapseOnOutsideTap = true,
    this.autoCollapseTimeout,
    this.maxExpansionRadius = 200.0,
    this.showLabels = true,
    this.labelTextStyle,
    this.enableHapticFeedback = true,
  });

  /// Create a copy of this configuration with updated values
  MenuConfiguration copyWith({
    List<MenuOption>? options,
    MenuExpansionDirection? expansionDirection,
    MenuAnimationStyle? animationStyle,
    Duration? expansionDuration,
    Duration? collapseDuration,
    Duration? staggerDelay,
    double? itemSpacing,
    double? itemSize,
    Color? backgroundColor,
    double? backgroundOpacity,
    bool? showBackground,
    double? itemBorderRadius,
    bool? autoCollapseOnOutsideTap,
    Duration? autoCollapseTimeout,
    double? maxExpansionRadius,
    bool? showLabels,
    TextStyle? labelTextStyle,
    bool? enableHapticFeedback,
  }) {
    return MenuConfiguration(
      options: options ?? this.options,
      expansionDirection: expansionDirection ?? this.expansionDirection,
      animationStyle: animationStyle ?? this.animationStyle,
      expansionDuration: expansionDuration ?? this.expansionDuration,
      collapseDuration: collapseDuration ?? this.collapseDuration,
      staggerDelay: staggerDelay ?? this.staggerDelay,
      itemSpacing: itemSpacing ?? this.itemSpacing,
      itemSize: itemSize ?? this.itemSize,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      backgroundOpacity: backgroundOpacity ?? this.backgroundOpacity,
      showBackground: showBackground ?? this.showBackground,
      itemBorderRadius: itemBorderRadius ?? this.itemBorderRadius,
      autoCollapseOnOutsideTap: autoCollapseOnOutsideTap ?? this.autoCollapseOnOutsideTap,
      autoCollapseTimeout: autoCollapseTimeout ?? this.autoCollapseTimeout,
      maxExpansionRadius: maxExpansionRadius ?? this.maxExpansionRadius,
      showLabels: showLabels ?? this.showLabels,
      labelTextStyle: labelTextStyle ?? this.labelTextStyle,
      enableHapticFeedback: enableHapticFeedback ?? this.enableHapticFeedback,
    );
  }

  /// Factory constructor for default menu configuration
  factory MenuConfiguration.defaultConfig() {
    return const MenuConfiguration(
      expansionDirection: MenuExpansionDirection.auto,
      animationStyle: MenuAnimationStyle.staggered,
      expansionDuration: Duration(milliseconds: 300),
      collapseDuration: Duration(milliseconds: 200),
      staggerDelay: Duration(milliseconds: 50),
      itemSpacing: 60.0,
      itemSize: 48.0,
      showBackground: true,
      autoCollapseOnOutsideTap: true,
      showLabels: true,
      enableHapticFeedback: true,
    );
  }

  /// Factory constructor for compact menu configuration
  factory MenuConfiguration.compact() {
    return const MenuConfiguration(
      expansionDirection: MenuExpansionDirection.circular,
      animationStyle: MenuAnimationStyle.scale,
      expansionDuration: Duration(milliseconds: 200),
      collapseDuration: Duration(milliseconds: 150),
      itemSpacing: 45.0,
      itemSize: 40.0,
      showBackground: false,
      showLabels: false,
      maxExpansionRadius: 120.0,
    );
  }

  /// Factory constructor for accessible menu configuration
  factory MenuConfiguration.accessible() {
    return const MenuConfiguration(
      expansionDirection: MenuExpansionDirection.down,
      animationStyle: MenuAnimationStyle.slide,
      expansionDuration: Duration(milliseconds: 400),
      collapseDuration: Duration(milliseconds: 300),
      itemSpacing: 80.0,
      itemSize: 56.0,
      showBackground: true,
      showLabels: true,
      enableHapticFeedback: true,
      autoCollapseTimeout: Duration(seconds: 10),
    );
  }

  /// Calculate menu item positions based on expansion direction and bubble position
  List<Offset> calculateItemPositions(Offset bubblePosition, Size screenSize) {
    final positions = <Offset>[];
    final itemCount = options.length;
    
    if (itemCount == 0) return positions;

    switch (expansionDirection) {
      case MenuExpansionDirection.up:
        for (int i = 0; i < itemCount; i++) {
          positions.add(Offset(
            bubblePosition.dx,
            bubblePosition.dy - (itemSpacing * (i + 1)),
          ));
        }
        break;
        
      case MenuExpansionDirection.down:
        for (int i = 0; i < itemCount; i++) {
          positions.add(Offset(
            bubblePosition.dx,
            bubblePosition.dy + (itemSpacing * (i + 1)),
          ));
        }
        break;
        
      case MenuExpansionDirection.left:
        for (int i = 0; i < itemCount; i++) {
          positions.add(Offset(
            bubblePosition.dx - (itemSpacing * (i + 1)),
            bubblePosition.dy,
          ));
        }
        break;
        
      case MenuExpansionDirection.right:
        for (int i = 0; i < itemCount; i++) {
          positions.add(Offset(
            bubblePosition.dx + (itemSpacing * (i + 1)),
            bubblePosition.dy,
          ));
        }
        break;
        
      case MenuExpansionDirection.circular:
        final angleStep = (2 * math.pi) / itemCount;
        for (int i = 0; i < itemCount; i++) {
          final angle = angleStep * i;
          positions.add(Offset(
            bubblePosition.dx + (itemSpacing * 0.8) * math.cos(angle),
            bubblePosition.dy + (itemSpacing * 0.8) * math.sin(angle),
          ));
        }
        break;
        
      case MenuExpansionDirection.auto:
        // Auto-determine best direction based on bubble position
        final direction = _determineBestDirection(bubblePosition, screenSize);
        final autoConfig = copyWith(expansionDirection: direction);
        return autoConfig.calculateItemPositions(bubblePosition, screenSize);
    }

    return positions;
  }

  /// Determine the best expansion direction based on bubble position and screen size
  MenuExpansionDirection _determineBestDirection(Offset bubblePosition, Size screenSize) {
    final centerX = screenSize.width / 2;
    final centerY = screenSize.height / 2;
    final requiredSpace = itemSpacing * options.length;

    // Check available space in each direction
    final spaceUp = bubblePosition.dy;
    final spaceDown = screenSize.height - bubblePosition.dy;
    final spaceLeft = bubblePosition.dx;
    final spaceRight = screenSize.width - bubblePosition.dx;

    // Prefer vertical expansion if bubble is near horizontal edges
    if (bubblePosition.dx < centerX * 0.3 || bubblePosition.dx > centerX * 1.7) {
      return spaceUp > spaceDown ? MenuExpansionDirection.up : MenuExpansionDirection.down;
    }

    // Prefer horizontal expansion if bubble is near vertical edges
    if (bubblePosition.dy < centerY * 0.3 || bubblePosition.dy > centerY * 1.7) {
      return spaceLeft > spaceRight ? MenuExpansionDirection.left : MenuExpansionDirection.right;
    }

    // Use circular if there's enough space around bubble
    if (spaceUp > requiredSpace * 0.7 && spaceDown > requiredSpace * 0.7 &&
        spaceLeft > requiredSpace * 0.7 && spaceRight > requiredSpace * 0.7) {
      return MenuExpansionDirection.circular;
    }

    // Default to direction with most space
    final maxSpace = [spaceUp, spaceDown, spaceLeft, spaceRight].reduce((a, b) => a > b ? a : b);
    if (maxSpace == spaceUp) return MenuExpansionDirection.up;
    if (maxSpace == spaceDown) return MenuExpansionDirection.down;
    if (maxSpace == spaceLeft) return MenuExpansionDirection.left;
    return MenuExpansionDirection.right;
  }

  /// Validate configuration values
  bool get isValid {
    return itemSpacing > 0 &&
           itemSize > 0 &&
           backgroundOpacity >= 0.0 && backgroundOpacity <= 1.0 &&
           maxExpansionRadius > 0 &&
           expansionDuration.inMilliseconds > 0 &&
           collapseDuration.inMilliseconds > 0;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MenuConfiguration &&
           other.options == options &&
           other.expansionDirection == expansionDirection &&
           other.animationStyle == animationStyle &&
           other.expansionDuration == expansionDuration &&
           other.collapseDuration == collapseDuration &&
           other.itemSpacing == itemSpacing &&
           other.itemSize == itemSize &&
           other.backgroundColor == backgroundColor &&
           other.showBackground == showBackground &&
           other.autoCollapseOnOutsideTap == autoCollapseOnOutsideTap;
  }

  @override
  int get hashCode {
    return Object.hash(
      options,
      expansionDirection,
      animationStyle,
      expansionDuration,
      collapseDuration,
      itemSpacing,
      itemSize,
      backgroundColor,
      showBackground,
      autoCollapseOnOutsideTap,
    );
  }

  @override
  String toString() {
    return 'MenuConfiguration('
           'optionsCount: ${options.length}, '
           'direction: $expansionDirection, '
           'animation: $animationStyle, '
           'itemSpacing: $itemSpacing'
           ')';
  }
}