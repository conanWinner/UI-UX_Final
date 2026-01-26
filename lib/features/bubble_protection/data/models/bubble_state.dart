/// Enum representing different states of the advanced bubble
enum BubbleState {
  /// Bubble is hidden and not visible
  hidden,
  
  /// Bubble is visible in normal state
  normal,
  
  /// Bubble is performing a scan operation
  scanning,
  
  /// Bubble is showing a warning state (red, blinking)
  warning,
  
  /// Bubble menu is expanded showing options
  menuExpanded,
}

/// Extension to provide state validation and transition logic
extension BubbleStateExtension on BubbleState {
  /// Check if transition to target state is valid
  bool canTransitionTo(BubbleState targetState) {
    switch (this) {
      case BubbleState.hidden:
        return targetState == BubbleState.normal;
      case BubbleState.normal:
        return true; // Normal can transition to any state
      case BubbleState.scanning:
        return targetState == BubbleState.normal || targetState == BubbleState.warning;
      case BubbleState.warning:
        return targetState == BubbleState.normal || targetState == BubbleState.menuExpanded;
      case BubbleState.menuExpanded:
        return targetState == BubbleState.normal;
    }
  }
  
  /// Get display name for the state
  String get displayName {
    switch (this) {
      case BubbleState.hidden:
        return 'Hidden';
      case BubbleState.normal:
        return 'Normal';
      case BubbleState.scanning:
        return 'Scanning';
      case BubbleState.warning:
        return 'Warning';
      case BubbleState.menuExpanded:
        return 'Menu Expanded';
    }
  }
  
  /// Check if bubble should be visible in this state
  bool get isVisible {
    return this != BubbleState.hidden;
  }
  
  /// Check if bubble is in an interactive state
  bool get isInteractive {
    return this == BubbleState.normal || this == BubbleState.warning;
  }
}