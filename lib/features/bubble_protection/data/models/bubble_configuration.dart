import 'dart:ui';

/// Configuration class for bubble appearance and behavior settings
class BubbleConfiguration {
  /// Current position of the bubble on screen
  final Offset position;
  
  /// Size of the bubble in logical pixels
  final double size;
  
  /// Color when bubble is in normal state
  final Color normalColor;
  
  /// Color when bubble is in warning state
  final Color warningColor;
  
  /// Color when bubble is scanning
  final Color scanningColor;
  
  /// Duration required for long press gesture
  final Duration longPressDuration;
  
  /// Whether bubble protection is enabled
  final bool isEnabled;
  
  /// Opacity of the bubble (0.0 to 1.0)
  final double opacity;
  
  /// Whether bubble should show animations
  final bool animationsEnabled;
  
  /// Sensitivity level for gesture detection (1-10)
  final int gestureSensitivity;
  
  /// Whether bubble should auto-hide when not in protected apps
  final bool autoHide;

  const BubbleConfiguration({
    this.position = const Offset(50, 100),
    this.size = 56.0,
    this.normalColor = const Color(0xFF2196F3),
    this.warningColor = const Color(0xFFFF5722),
    this.scanningColor = const Color(0xFF4CAF50),
    this.longPressDuration = const Duration(seconds: 3),
    this.isEnabled = true,
    this.opacity = 0.9,
    this.animationsEnabled = true,
    this.gestureSensitivity = 5,
    this.autoHide = true,
  });

  /// Create a copy of this configuration with updated values
  BubbleConfiguration copyWith({
    Offset? position,
    double? size,
    Color? normalColor,
    Color? warningColor,
    Color? scanningColor,
    Duration? longPressDuration,
    bool? isEnabled,
    double? opacity,
    bool? animationsEnabled,
    int? gestureSensitivity,
    bool? autoHide,
  }) {
    return BubbleConfiguration(
      position: position ?? this.position,
      size: size ?? this.size,
      normalColor: normalColor ?? this.normalColor,
      warningColor: warningColor ?? this.warningColor,
      scanningColor: scanningColor ?? this.scanningColor,
      longPressDuration: longPressDuration ?? this.longPressDuration,
      isEnabled: isEnabled ?? this.isEnabled,
      opacity: opacity ?? this.opacity,
      animationsEnabled: animationsEnabled ?? this.animationsEnabled,
      gestureSensitivity: gestureSensitivity ?? this.gestureSensitivity,
      autoHide: autoHide ?? this.autoHide,
    );
  }

  /// Validate configuration values
  bool get isValid {
    return size > 0 &&
           opacity >= 0.0 && opacity <= 1.0 &&
           gestureSensitivity >= 1 && gestureSensitivity <= 10 &&
           longPressDuration.inMilliseconds > 0;
  }

  /// Convert to map for storage
  Map<String, dynamic> toMap() {
    return {
      'position_x': position.dx,
      'position_y': position.dy,
      'size': size,
      'normal_color': normalColor.value,
      'warning_color': warningColor.value,
      'scanning_color': scanningColor.value,
      'long_press_duration_ms': longPressDuration.inMilliseconds,
      'is_enabled': isEnabled,
      'opacity': opacity,
      'animations_enabled': animationsEnabled,
      'gesture_sensitivity': gestureSensitivity,
      'auto_hide': autoHide,
    };
  }

  /// Create from map (for loading from storage)
  factory BubbleConfiguration.fromMap(Map<String, dynamic> map) {
    return BubbleConfiguration(
      position: Offset(
        (map['position_x'] as num?)?.toDouble() ?? 50.0,
        (map['position_y'] as num?)?.toDouble() ?? 100.0,
      ),
      size: (map['size'] as num?)?.toDouble() ?? 56.0,
      normalColor: Color(map['normal_color'] as int? ?? 0xFF2196F3),
      warningColor: Color(map['warning_color'] as int? ?? 0xFFFF5722),
      scanningColor: Color(map['scanning_color'] as int? ?? 0xFF4CAF50),
      longPressDuration: Duration(
        milliseconds: map['long_press_duration_ms'] as int? ?? 3000,
      ),
      isEnabled: map['is_enabled'] as bool? ?? true,
      opacity: (map['opacity'] as num?)?.toDouble() ?? 0.9,
      animationsEnabled: map['animations_enabled'] as bool? ?? true,
      gestureSensitivity: map['gesture_sensitivity'] as int? ?? 5,
      autoHide: map['auto_hide'] as bool? ?? true,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BubbleConfiguration &&
           other.position == position &&
           other.size == size &&
           other.normalColor == normalColor &&
           other.warningColor == warningColor &&
           other.scanningColor == scanningColor &&
           other.longPressDuration == longPressDuration &&
           other.isEnabled == isEnabled &&
           other.opacity == opacity &&
           other.animationsEnabled == animationsEnabled &&
           other.gestureSensitivity == gestureSensitivity &&
           other.autoHide == autoHide;
  }

  @override
  int get hashCode {
    return Object.hash(
      position,
      size,
      normalColor,
      warningColor,
      scanningColor,
      longPressDuration,
      isEnabled,
      opacity,
      animationsEnabled,
      gestureSensitivity,
      autoHide,
    );
  }

  @override
  String toString() {
    return 'BubbleConfiguration('
           'position: $position, '
           'size: $size, '
           'isEnabled: $isEnabled, '
           'opacity: $opacity'
           ')';
  }
}