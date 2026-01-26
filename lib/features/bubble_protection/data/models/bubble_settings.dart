import 'dart:ui';

/// Settings model for bubble protection configuration
class BubbleSettings {
  /// Sensitivity level for gesture detection (1-10)
  final int gestureSensitivity;
  
  /// Duration required for long press gesture in seconds
  final int longPressDurationSeconds;
  
  /// Bubble position on screen
  final Offset bubblePosition;
  
  /// Bubble size in logical pixels
  final double bubbleSize;
  
  /// Bubble opacity (0.0 to 1.0)
  final double bubbleOpacity;
  
  /// Whether animations are enabled
  final bool animationsEnabled;
  
  /// Whether bubble should auto-hide when not in protected apps
  final bool autoHide;
  
  /// Whether bubble protection is enabled
  final bool isEnabled;
  
  /// List of protected app package names
  final List<String> protectedApps;
  
  /// Bubble colors
  final Color normalColor;
  final Color warningColor;
  final Color scanningColor;

  const BubbleSettings({
    this.gestureSensitivity = 5,
    this.longPressDurationSeconds = 3,
    this.bubblePosition = const Offset(50, 100),
    this.bubbleSize = 56.0,
    this.bubbleOpacity = 0.9,
    this.animationsEnabled = true,
    this.autoHide = true,
    this.isEnabled = true,
    this.protectedApps = const [],
    this.normalColor = const Color(0xFF00BFA5),
    this.warningColor = const Color(0xFFE14747),
    this.scanningColor = const Color(0xFF40C58B),
  });

  /// Create a copy with updated values
  BubbleSettings copyWith({
    int? gestureSensitivity,
    int? longPressDurationSeconds,
    Offset? bubblePosition,
    double? bubbleSize,
    double? bubbleOpacity,
    bool? animationsEnabled,
    bool? autoHide,
    bool? isEnabled,
    List<String>? protectedApps,
    Color? normalColor,
    Color? warningColor,
    Color? scanningColor,
  }) {
    return BubbleSettings(
      gestureSensitivity: gestureSensitivity ?? this.gestureSensitivity,
      longPressDurationSeconds: longPressDurationSeconds ?? this.longPressDurationSeconds,
      bubblePosition: bubblePosition ?? this.bubblePosition,
      bubbleSize: bubbleSize ?? this.bubbleSize,
      bubbleOpacity: bubbleOpacity ?? this.bubbleOpacity,
      animationsEnabled: animationsEnabled ?? this.animationsEnabled,
      autoHide: autoHide ?? this.autoHide,
      isEnabled: isEnabled ?? this.isEnabled,
      protectedApps: protectedApps ?? this.protectedApps,
      normalColor: normalColor ?? this.normalColor,
      warningColor: warningColor ?? this.warningColor,
      scanningColor: scanningColor ?? this.scanningColor,
    );
  }

  /// Validate settings values
  bool get isValid {
    return gestureSensitivity >= 1 && gestureSensitivity <= 10 &&
           longPressDurationSeconds >= 1 && longPressDurationSeconds <= 10 &&
           bubbleSize > 0 && bubbleSize <= 100 &&
           bubbleOpacity >= 0.0 && bubbleOpacity <= 1.0;
  }

  /// Convert to map for storage
  Map<String, dynamic> toMap() {
    return {
      'gesture_sensitivity': gestureSensitivity,
      'long_press_duration_seconds': longPressDurationSeconds,
      'bubble_position_x': bubblePosition.dx,
      'bubble_position_y': bubblePosition.dy,
      'bubble_size': bubbleSize,
      'bubble_opacity': bubbleOpacity,
      'animations_enabled': animationsEnabled,
      'auto_hide': autoHide,
      'is_enabled': isEnabled,
      'protected_apps': protectedApps,
      'normal_color': normalColor.value,
      'warning_color': warningColor.value,
      'scanning_color': scanningColor.value,
    };
  }

  /// Create from map (for loading from storage)
  factory BubbleSettings.fromMap(Map<String, dynamic> map) {
    return BubbleSettings(
      gestureSensitivity: map['gesture_sensitivity'] as int? ?? 5,
      longPressDurationSeconds: map['long_press_duration_seconds'] as int? ?? 3,
      bubblePosition: Offset(
        (map['bubble_position_x'] as num?)?.toDouble() ?? 50.0,
        (map['bubble_position_y'] as num?)?.toDouble() ?? 100.0,
      ),
      bubbleSize: (map['bubble_size'] as num?)?.toDouble() ?? 56.0,
      bubbleOpacity: (map['bubble_opacity'] as num?)?.toDouble() ?? 0.9,
      animationsEnabled: map['animations_enabled'] as bool? ?? true,
      autoHide: map['auto_hide'] as bool? ?? true,
      isEnabled: map['is_enabled'] as bool? ?? true,
      protectedApps: List<String>.from(map['protected_apps'] as List? ?? []),
      normalColor: Color(map['normal_color'] as int? ?? 0xFF00BFA5),
      warningColor: Color(map['warning_color'] as int? ?? 0xFFE14747),
      scanningColor: Color(map['scanning_color'] as int? ?? 0xFF40C58B),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BubbleSettings &&
           other.gestureSensitivity == gestureSensitivity &&
           other.longPressDurationSeconds == longPressDurationSeconds &&
           other.bubblePosition == bubblePosition &&
           other.bubbleSize == bubbleSize &&
           other.bubbleOpacity == bubbleOpacity &&
           other.animationsEnabled == animationsEnabled &&
           other.autoHide == autoHide &&
           other.isEnabled == isEnabled &&
           other.protectedApps.toString() == protectedApps.toString() &&
           other.normalColor == normalColor &&
           other.warningColor == warningColor &&
           other.scanningColor == scanningColor;
  }

  @override
  int get hashCode {
    return Object.hash(
      gestureSensitivity,
      longPressDurationSeconds,
      bubblePosition,
      bubbleSize,
      bubbleOpacity,
      animationsEnabled,
      autoHide,
      isEnabled,
      protectedApps,
      normalColor,
      warningColor,
      scanningColor,
    );
  }

  @override
  String toString() {
    return 'BubbleSettings('
           'gestureSensitivity: $gestureSensitivity, '
           'longPressDurationSeconds: $longPressDurationSeconds, '
           'isEnabled: $isEnabled, '
           'protectedApps: ${protectedApps.length} apps'
           ')';
  }
}