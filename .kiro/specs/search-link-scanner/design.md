# Design Document - Search Link Scanner

## Overview

Search Link Scanner là một hệ thống bảo vệ real-time hoạt động như một lớp overlay trên Google Search. Hệ thống sử dụng Android Accessibility Service để phát hiện và quét các link trong kết quả tìm kiếm, sau đó hiển thị cảnh báo trực quan ngay trên giao diện Google mà không làm gián đoạn trải nghiệm người dùng.

## Architecture

### High-Level Architecture

```mermaid
graph TB
    A[Google Search App/Browser] --> B[LinkScannerAccessibilityService]
    B --> C[URL Detection Engine]
    C --> D[Link Safety Analyzer]
    D --> E[Threat Database]
    D --> F[Overlay Warning System]
    F --> A
    
    G[ShieldNet App] --> H[Link Scanner Settings]
    H --> I[Service Controller]
    I --> B
    
    J[Background Services] --> K[Threat Database Updater]
    K --> E
```

### Component Architecture

```mermaid
graph LR
    subgraph "Flutter Layer"
        A[Link Scanner Settings UI]
        B[Service Status Monitor]
        C[Link Scanner Service Bridge]
    end
    
    subgraph "Native Android Layer"
        D[LinkScannerAccessibilityService]
        E[URL Detection Engine]
        F[Safety Analyzer]
        G[Overlay Manager]
        H[Notification Manager]
    end
    
    subgraph "Data Layer"
        I[Threat Database]
        J[Settings Storage]
        K[Scan Cache]
    end
    
    A --> C
    B --> C
    C --> D
    D --> E
    E --> F
    F --> G
    F --> H
    F --> I
    D --> J
    E --> K
```

## Components and Interfaces

### 1. Flutter Components

#### LinkScannerController
```dart
class LinkScannerController {
  // Service management
  Future<bool> hasAccessibilityPermission();
  Future<void> requestAccessibilityPermission();
  Future<bool> isServiceActive();
  
  // Settings management
  Future<void> enableScanning();
  Future<void> disableScanning();
  Future<void> setWarningLevel(WarningLevel level);
  Future<WarningLevel> getWarningLevel();
  
  // Statistics
  Future<ScanStatistics> getStatistics();
}
```

#### LinkScannerSettingsScreen
- Toggle bật/tắt chức năng
- Chọn mức độ cảnh báo (Only Dangerous / Include Warnings)
- Hiển thị trạng thái service
- Thống kê số link đã quét và phát hiện

### 2. Native Android Components

#### Enhanced LinkScannerAccessibilityService
```kotlin
class LinkScannerAccessibilityService : AccessibilityService() {
    // Core functionality
    fun onAccessibilityEvent(event: AccessibilityEvent)
    fun scanForLinks()
    fun processUrl(url: String)
    
    // Overlay management
    fun showOverlayWarning(url: String, position: Rect, status: SafetyStatus)
    fun hideOverlayWarning(url: String)
    
    // Settings integration
    fun updateSettings(settings: ScannerSettings)
}
```

#### URLDetectionEngine
```kotlin
class URLDetectionEngine {
    fun extractUrlsFromNode(node: AccessibilityNodeInfo): List<DetectedUrl>
    fun isValidUrl(text: String): Boolean
    fun getUrlPosition(node: AccessibilityNodeInfo): Rect
}

data class DetectedUrl(
    val url: String,
    val displayText: String,
    val position: Rect,
    val nodeInfo: AccessibilityNodeInfo
)
```

#### SafetyAnalyzer
```kotlin
class SafetyAnalyzer {
    suspend fun analyzeUrl(url: String): ScanResult
    fun checkThreatDatabase(url: String): ThreatInfo?
    fun analyzeDomain(domain: String): DomainRisk
    fun analyzeUrlPattern(url: String): PatternRisk
}

data class ScanResult(
    val url: String,
    val status: SafetyStatus,
    val threats: List<ThreatType>,
    val confidence: Float,
    val scanTime: Long
)
```

#### OverlayWarningManager
```kotlin
class OverlayWarningManager {
    fun createWarningOverlay(url: String, position: Rect, status: SafetyStatus): View
    fun showWarning(overlay: View)
    fun hideWarning(url: String)
    fun updateWarningPosition(url: String, newPosition: Rect)
}
```

### 3. Data Models

#### Enhanced ScannedLink
```dart
class ScannedLink {
  final String url;
  final String displayText;
  final SafetyStatus status;
  final List<ThreatType> threats;
  final DateTime scannedAt;
  final double confidence;
  final Duration scanDuration;
  final String sourceApp;
}

enum SafetyStatus {
  safe,
  warning, 
  dangerous,
  unknown,
  scanning
}

enum ThreatType {
  phishing,
  malware,
  spam,
  scam,
  suspicious_domain,
  fake_promotion,
  adult_content
}
```

#### ScannerSettings
```dart
class ScannerSettings {
  final bool enabled;
  final WarningLevel warningLevel;
  final bool showNotifications;
  final bool enableOverlay;
  final List<String> whitelistedDomains;
  final Duration scanTimeout;
}

enum WarningLevel {
  dangerousOnly,
  includeWarnings,
  all
}
```

## Data Models

### Threat Database Schema
```json
{
  "domains": {
    "clubvegaming.com": {
      "status": "dangerous",
      "threats": ["phishing", "scam"],
      "confidence": 0.95,
      "lastUpdated": "2026-01-16T10:00:00Z"
    }
  },
  "patterns": {
    "free_money": {
      "regex": "free.*money|win.*prize",
      "status": "warning",
      "threats": ["suspicious_content"]
    }
  },
  "tlds": {
    ".tk": {"risk": "high", "reason": "commonly_abused"},
    ".ml": {"risk": "high", "reason": "commonly_abused"}
  }
}
```

### Scan Cache
```json
{
  "cache": {
    "https://example.com": {
      "result": {
        "status": "safe",
        "threats": [],
        "confidence": 0.9
      },
      "timestamp": 1642320000000,
      "ttl": 3600000
    }
  }
}
```

## Error Handling

### Service Errors
```kotlin
sealed class LinkScannerError {
    object AccessibilityPermissionDenied : LinkScannerError()
    object OverlayPermissionDenied : LinkScannerError()
    object ServiceNotRunning : LinkScannerError()
    data class ScanTimeout(val url: String) : LinkScannerError()
    data class NetworkError(val message: String) : LinkScannerError()
}
```

### Error Recovery Strategies
1. **Permission Errors**: Tự động redirect đến settings
2. **Network Errors**: Sử dụng cached results và offline patterns
3. **Service Crashes**: Auto-restart với exponential backoff
4. **Overlay Errors**: Fallback to notifications

## Testing Strategy

### Unit Tests
- URL detection algorithms
- Safety analysis logic
- Threat database queries
- Settings management

### Integration Tests
- Flutter-Native communication
- Accessibility service integration
- Overlay positioning accuracy
- Multi-app compatibility

### Manual Testing Scenarios
```
Test Case 1: Google Search App
1. Mở Google Search app
2. Tìm kiếm "clubvegaming"
3. Verify: "Not Safe" overlay xuất hiện bên cạnh link nguy hiểm
4. Tap overlay → Verify: Popup hiển thị chi tiết threat

Test Case 2: Chrome Browser
1. Mở Chrome, truy cập google.com
2. Tìm kiếm "free money win prize"
3. Verify: "Warning" overlay xuất hiện
4. Cuộn trang → Verify: Overlay vẫn theo đúng vị trí

Test Case 3: Settings Integration
1. Vào ShieldNet app → Link Scanner Settings
2. Tắt chức năng
3. Tìm kiếm trên Google → Verify: Không có overlay
4. Bật lại → Verify: Overlay hoạt động trở lại
```

### Performance Testing
- Scan latency: < 2 seconds per URL
- Memory usage: < 50MB additional
- Battery impact: < 5% per day
- CPU usage: < 10% during active scanning

## Implementation Phases

### Phase 1: Enhanced Service Foundation
- Upgrade LinkScannerAccessibilityService
- Implement URLDetectionEngine
- Basic overlay system
- Settings integration

### Phase 2: Advanced Safety Analysis
- Implement SafetyAnalyzer with threat database
- Add pattern matching
- Implement caching system
- Performance optimization

### Phase 3: UI/UX Polish
- Advanced overlay designs
- Detailed threat information popups
- Statistics and reporting
- Multi-browser support

### Phase 4: Intelligence & Updates
- Cloud threat database integration
- Machine learning threat detection
- User feedback system
- Auto-update mechanisms

## Security Considerations

### Privacy Protection
- Không lưu trữ URL cá nhân
- Chỉ gửi domain hash để check threat database
- Local processing ưu tiên
- Opt-out mechanism

### Performance Safeguards
- Rate limiting: Max 10 URLs/second
- Timeout protection: 3 seconds max per scan
- Memory limits: Auto-cleanup old overlays
- Battery optimization: Pause khi low battery

### Accessibility Compliance
- Không can thiệp vào screen readers
- Preserve original accessibility tree
- Minimal performance impact
- Graceful degradation