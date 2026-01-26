# Implementation Plan

- [x] 1. Nâng cấp cấu trúc dữ liệu và models
  - Tạo enhanced ScannedLink model với các trường mới (confidence, scanDuration, sourceApp)
  - Implement ScannerSettings model với WarningLevel enum
  - Tạo ThreatType enum và ScanResult data class
  - _Requirements: 1.1, 3.1, 4.2_

- [x] 2. Xây dựng URL Detection Engine
- [x] 2.1 Tạo URLDetectionEngine class
  - Implement logic phát hiện URL từ AccessibilityNodeInfo
  - Tạo method extractUrlsFromNode để lấy URL và vị trí
  - Implement isValidUrl validation với regex patterns
  - _Requirements: 1.1, 2.1_

- [x] 2.2 Implement DetectedUrl data class
  - Tạo model chứa URL, displayText, position và nodeInfo
  - Implement helper methods để xử lý position coordinates
  - _Requirements: 1.1, 2.1_

- [x] 3. Phát triển Safety Analyzer System
- [x] 3.1 Tạo SafetyAnalyzer class
  - Implement analyzeUrl method với threat detection logic
  - Tạo checkThreatDatabase method để query local database
  - Implement analyzeDomain và analyzeUrlPattern methods
  - _Requirements: 1.3, 1.4, 4.2_

- [x] 3.2 Xây dựng Threat Database
  - Tạo JSON structure cho domains, patterns và TLDs
  - Implement database loader và query methods
  - Tạo mock data cho testing (clubvegaming.com, .tk domains, etc.)
  - _Requirements: 1.3, 1.4_

- [x] 3.3 Implement caching system
  - Tạo ScanCache class để lưu trữ kết quả scan
  - Implement TTL (Time To Live) logic cho cache entries
  - Tạo cache cleanup mechanism
  - _Requirements: 1.5, 2.3_

- [x] 4. Xây dựng Overlay Warning System
- [x] 4.1 Tạo OverlayWarningManager class
  - Implement createWarningOverlay method để tạo overlay views
  - Tạo showWarning và hideWarning methods
  - Implement updateWarningPosition cho dynamic positioning
  - _Requirements: 1.3, 1.4, 2.2_

- [x] 4.2 Thiết kế overlay UI components
  - Tạo warning overlay layouts (Not Safe màu đỏ, Warning màu vàng)
  - Implement overlay positioning logic relative to detected URLs
  - Tạo animation effects cho overlay appearance
  - _Requirements: 1.3, 1.4_

- [x] 4.3 Implement overlay interaction handling
  - Tạo tap handler cho overlay để hiển thị detailed popup
  - Implement popup với threat information và recommendations
  - Tạo feedback mechanism cho false positive reports
  - _Requirements: 4.1, 4.3, 4.4_

- [x] 5. Nâng cấp LinkScannerAccessibilityService
- [x] 5.1 Enhance service core functionality
  - Upgrade onAccessibilityEvent để handle Google Search apps
  - Implement improved scanForLinks với URLDetectionEngine integration
  - Tạo processUrl method với SafetyAnalyzer integration
  - _Requirements: 1.1, 1.2, 2.1, 2.2_

- [x] 5.2 Integrate overlay system với accessibility service
  - Connect OverlayWarningManager với accessibility service
  - Implement overlay lifecycle management
  - Tạo overlay cleanup khi user navigate away
  - _Requirements: 1.3, 1.4, 2.2_

- [x] 5.3 Implement settings integration
  - Tạo updateSettings method để receive settings từ Flutter
  - Implement real-time settings application
  - Tạo service enable/disable mechanism
  - _Requirements: 3.1, 3.2, 3.4_

- [x] 6. Phát triển Flutter Controller và UI
- [x] 6.1 Tạo LinkScannerController
  - Implement service management methods (hasPermission, requestPermission, isActive)
  - Tạo settings management methods (enable/disable, setWarningLevel)
  - Implement statistics methods để track scan results
  - _Requirements: 3.1, 3.2, 3.3_

- [x] 6.2 Xây dựng LinkScannerSettingsScreen
  - Tạo UI với toggle bật/tắt chức năng
  - Implement warning level selector (Dangerous Only / Include Warnings)
  - Tạo service status indicator và permission request buttons
  - Hiển thị scan statistics (số link đã quét, threats detected)
  - _Requirements: 3.1, 3.2, 3.3_

- [x] 6.3 Integrate với existing app navigation
  - Thêm Link Scanner settings vào main navigation
  - Tạo quick access từ home screen
  - Implement deep linking cho settings screen
  - _Requirements: 3.1_

- [x] 7. Implement multi-browser support
- [x] 7.1 Extend service để support Chrome browser
  - Thêm Chrome package detection vào accessibility service
  - Implement Google Search detection trong Chrome
  - Test overlay positioning trong Chrome webview
  - _Requirements: 5.2_

- [x] 7.2 Add support cho các browsers khác
  - Implement Firefox và Edge browser support
  - Tạo browser detection logic
  - Handle different webview structures
  - _Requirements: 5.3_

- [x] 7.3 Implement unsupported app notification
  - Detect khi user search trên unsupported apps
  - Hiển thị notification về limitation
  - Provide guidance về supported browsers
  - _Requirements: 5.4_

- [x] 8. Performance optimization và error handling
- [x] 8.1 Implement performance safeguards
  - Tạo rate limiting (max 10 URLs/second)
  - Implement scan timeout protection (3 seconds max)
  - Tạo memory management cho overlays
  - _Requirements: 1.5, 2.3_

- [x] 8.2 Enhance error handling
  - Implement LinkScannerError sealed class
  - Tạo error recovery strategies
  - Implement graceful degradation khi permissions denied
  - _Requirements: 3.2, 5.4_

- [x] 8.3 Add logging và monitoring
  - Implement comprehensive logging cho debugging
  - Tạo performance metrics collection
  - Implement crash reporting mechanism
  - _Requirements: 1.5, 2.3_

- [ ] 9. Testing và validation
- [ ] 9.1 Viết unit tests cho core components
  - Test URLDetectionEngine với various input formats
  - Test SafetyAnalyzer với mock threat database
  - Test OverlayWarningManager positioning logic
  - _Requirements: 1.1, 1.3, 2.1_

- [ ] 9.2 Tạo integration tests
  - Test Flutter-Native communication
  - Test accessibility service integration
  - Test multi-browser compatibility
  - _Requirements: 5.1, 5.2, 5.3_

- [ ] 9.3 Manual testing scenarios
  - Test trên Google Search app với various search terms
  - Test overlay positioning khi scroll
  - Test settings integration end-to-end
  - Verify performance under load
  - _Requirements: 1.1, 1.2, 2.1, 2.2, 3.4_