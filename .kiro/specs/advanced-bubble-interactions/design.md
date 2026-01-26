# Design Document

## Overview

The Advanced Bubble Interactions system enhances the existing floating bubble with sophisticated UI animations, accessibility-based quick scanning, and real-time threat detection. The design focuses on performance optimization, smooth user experience, and comprehensive security coverage across protected applications.

## Architecture

### High-Level Architecture

```mermaid
graph TB
    A[Flutter UI Layer] --> B[Bubble Controller]
    B --> C[Animation Engine]
    B --> D[Gesture Handler]
    B --> E[Method Channel]
    
    E --> F[Native Android Layer]
    F --> G[Accessibility Service]
    F --> H[Overlay Manager]
    F --> I[App Monitor]
    
    G --> J[Node Tree Scanner]
    J --> K[URL Extractor]
    K --> L[Security Analyzer]
    
    L --> M[Local Blacklist]
    L --> N[Google Safe Browsing API]
    
    H --> O[Warning Overlay]
    I --> P[Foreground App Detector]
```

### Component Interaction Flow

1. **Bubble Display**: App Monitor detects protected app → Bubble Controller shows bubble
2. **Tap Interaction**: Gesture Handler detects tap → Animation Engine performs 360° rotation → Menu expansion
3. **Long Press Scan**: Gesture Handler detects 3s press → Accessibility Service scans → URL extraction → Security analysis
4. **Threat Detection**: Security Analyzer finds threat → Warning Overlay displays → User decision handling

## Components and Interfaces

### Flutter Layer Components

#### BubbleController
```dart
class BubbleController extends ChangeNotifier {
  // State management for bubble visibility and interactions
  BubbleState _state;
  AnimationController _animationController;
  
  // Core methods
  Future<void> showBubble();
  Future<void> hideBubble();
  Future<void> performQuickScan();
  void handleTapGesture();
  void handleLongPressGesture();
}
```

#### AnimationEngine
```dart
class AnimationEngine {
  // Animation definitions
  Animation<double> rotationAnimation;
  Animation<double> radarAnimation;
  Animation<Offset> menuExpansionAnimation;
  
  // Animation methods
  Future<void> performRotation360();
  Future<void> showRadarEffect();
  Future<void> expandMenu();
  Future<void> collapseMenu();
}
```

#### GestureHandler
```dart
class GestureHandler {
  Timer? _longPressTimer;
  
  void onTapDown(TapDownDetails details);
  void onTapUp(TapUpDetails details);
  void onTapCancel();
  void onLongPressStart();
  void onLongPressEnd();
}
```

### Native Android Components

#### AccessibilityService Enhancement
```kotlin
class AdvancedAccessibilityService : AccessibilityService() {
    // Node tree traversal for URL extraction
    fun performNodeTreeScan(rootNode: AccessibilityNodeInfo): List<String>
    
    // Real-time text monitoring for browsers
    fun enableTextChangeMonitoring()
    
    // URL extraction with regex
    fun extractUrlsFromNode(node: AccessibilityNodeInfo): List<String>
}
```

#### OverlayManager
```kotlin
class OverlayManager {
    // Bubble overlay management
    fun showBubble(position: Point)
    fun hideBubble()
    fun updateBubbleState(state: BubbleState)
    
    // Warning overlay management
    fun showWarningOverlay(threatInfo: ThreatInfo)
    fun hideWarningOverlay()
}
```

#### AppMonitor
```kotlin
class AppMonitor {
    // Foreground app detection
    fun getCurrentForegroundApp(): String
    fun isProtectedApp(packageName: String): Boolean
    fun registerAppChangeListener(listener: AppChangeListener)
}
```

## Data Models

### BubbleState
```dart
enum BubbleState {
  hidden,
  normal,
  scanning,
  warning,
  menuExpanded
}

class BubbleConfiguration {
  final Offset position;
  final double size;
  final Color normalColor;
  final Color warningColor;
  final Duration longPressDuration;
  final bool isEnabled;
}
```

### ScanResult
```dart
class QuickScanResult {
  final List<String> extractedUrls;
  final List<ThreatInfo> threats;
  final Duration scanDuration;
  final String sourceApp;
  final DateTime timestamp;
}

class ThreatInfo {
  final String url;
  final ThreatLevel level;
  final String description;
  final ThreatSource source; // local_blacklist, safe_browsing_api
}
```

### MenuOption
```dart
class MenuOption {
  final String title;
  final IconData icon;
  final VoidCallback onTap;
  final bool isEnabled;
}
```

## Error Handling

### Accessibility Service Errors
- **Permission Denied**: Show permission request dialog with step-by-step guide
- **Service Unavailable**: Fallback to OCR-based scanning with user notification
- **Node Tree Access Failed**: Retry mechanism with exponential backoff

### Network Errors
- **API Timeout**: Use cached results and local blacklist only
- **Rate Limiting**: Implement request queuing and retry logic
- **Invalid Response**: Log error and fallback to local blacklist

### UI Errors
- **Animation Failures**: Graceful degradation to simple state changes
- **Overlay Permission Issues**: Guide user through system settings
- **Memory Constraints**: Reduce animation complexity and cache size

## Testing Strategy

### Unit Tests
- **BubbleController**: State transitions and gesture handling
- **AnimationEngine**: Animation timing and completion
- **URL Extraction**: Regex pattern matching and edge cases
- **Security Analysis**: Threat detection accuracy

### Integration Tests
- **Flutter-Native Communication**: MethodChannel reliability
- **Accessibility Service Integration**: Node tree scanning accuracy
- **Real-time Monitoring**: Browser text change detection
- **Warning System**: End-to-end threat response flow

### Performance Tests
- **Scan Performance**: Quick scan completion under 2 seconds
- **Memory Usage**: Bubble overlay memory footprint
- **Battery Impact**: Accessibility service power consumption
- **Animation Smoothness**: 60fps maintenance during interactions

### User Experience Tests
- **Gesture Recognition**: Tap vs long press accuracy
- **Visual Feedback**: Animation clarity and timing
- **Warning Effectiveness**: User comprehension of threat levels
- **Accessibility**: Screen reader compatibility

## Implementation Phases

### Phase 1: Core Bubble Infrastructure
- Basic bubble overlay with drag functionality
- Gesture detection and handling
- Simple animation system
- Method channel communication

### Phase 2: Advanced Interactions
- 360° rotation animation
- Menu expansion system
- Radar effect implementation
- State management enhancement

### Phase 3: Quick Scan Integration
- Accessibility service enhancement
- Node tree traversal implementation
- URL extraction and regex matching
- Performance optimization

### Phase 4: Security Integration
- Local blacklist integration
- Google Safe Browsing API integration
- Threat analysis and caching
- Warning overlay system

### Phase 5: Real-time Monitoring
- Browser text change monitoring
- Foreground app detection
- Protected app filtering
- Performance tuning

## Security Considerations

### Privacy Protection
- **Local Processing**: URL analysis performed locally when possible
- **Data Minimization**: Only extract necessary URL information
- **Secure Storage**: Encrypted storage for blacklist and cache
- **User Consent**: Clear permissions and data usage disclosure

### Performance Optimization
- **Lazy Loading**: Load components only when needed
- **Efficient Caching**: Smart cache management with TTL
- **Background Processing**: Non-blocking security analysis
- **Resource Management**: Automatic cleanup and memory management

### Accessibility Compliance
- **Screen Reader Support**: Proper semantic labeling
- **High Contrast**: Alternative color schemes for visibility
- **Touch Target Size**: Minimum 44dp touch targets
- **Keyboard Navigation**: Full keyboard accessibility support