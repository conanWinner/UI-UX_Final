# Implementation Plan

- [x] 1. Set up core bubble infrastructure and state management
  - Create BubbleController class with state management and animation controllers
  - Implement basic bubble state enum and configuration data models
  - Set up method channel communication between Flutter and native Android
  - _Requirements: 1.4, 7.3_

- [x] 1.1 Create bubble state management system
  - Implement BubbleState enum with hidden, normal, scanning, warning, menuExpanded states
  - Create BubbleConfiguration class for position, size, colors, and timing settings
  - Write state transition logic with proper validation
  - _Requirements: 1.3, 7.4_

- [x] 1.2 Implement basic bubble controller
  - Create BubbleController extending ChangeNotifier for state management
  - Add methods for showBubble(), hideBubble(), and state updates
  - Implement position tracking and bubble visibility logic
  - _Requirements: 1.4, 7.1, 7.2_

- [x] 1.3 Set up Flutter-Native method channel
  - Create MethodChannel for bubble communication with native Android
  - Define method signatures for bubble control, scanning, and app monitoring
  - Implement error handling and timeout mechanisms for native calls
  - _Requirements: 2.5, 3.4_

- [x] 1.4 Write unit tests for bubble controller
  - Create tests for state transitions and validation logic
  - Test method channel communication and error scenarios
  - Verify bubble position and configuration management
  - _Requirements: 1.3, 7.4_

- [-] 2. Implement gesture detection and basic animations
  - Create GestureHandler class for tap and long press detection
  - Implement AnimationEngine with 360° rotation and basic effects
  - Add gesture recognition with proper timing and feedback
  - _Requirements: 1.1, 2.1, 2.2_

- [x] 2.1 Create gesture handler system
  - Implement GestureHandler class with tap and long press detection
  - Add timer-based long press recognition with 3-second threshold
  - Create gesture state management and callback system
  - _Requirements: 1.1, 2.1, 2.2_

- [x] 2.2 Implement animation engine
  - Create AnimationEngine class with rotation, radar, and expansion animations
  - Implement performRotation360() method with smooth 360-degree rotation
  - Add showRadarEffect() method with expanding circle animation
  - _Requirements: 1.1, 2.2_

- [x] 2.3 Create bubble widget with animations
  - Build Flutter widget for bubble display with drag functionality
  - Integrate gesture detection with animation triggers
  - Implement smooth position updates and boundary constraints
  - _Requirements: 1.1, 1.4_

- [ ] 2.4 Write animation and gesture tests
  - Test gesture recognition accuracy and timing
  - Verify animation completion and smoothness
  - Test drag functionality and boundary handling
  - _Requirements: 1.1, 2.1_

- [-] 3. Develop menu expansion system
  - Create expandable menu with settings, history, clipboard, and toggle options
  - Implement menu animation with smooth expansion and collapse
  - Add menu option handling and navigation
  - _Requirements: 1.2, 1.5, 8.1, 8.2_

- [x] 3.1 Create menu data models
  - Implement MenuOption class with title, icon, callback, and enabled state
  - Create menu configuration with positioning and animation settings
  - Define menu item types for different bubble actions
  - _Requirements: 1.2, 8.1_

- [x] 3.2 Implement menu expansion animations
  - Add expandMenu() and collapseMenu() methods to AnimationEngine
  - Create smooth menu item positioning with staggered animations
  - Implement menu background and overlay effects
  - _Requirements: 1.2, 1.5_

- [x] 3.3 Build menu widget and interactions
  - Create expandable menu widget with proper positioning
  - Implement menu item tap handling and navigation
  - Add menu auto-collapse when tapping outside
  - _Requirements: 1.2, 1.5, 8.1_

- [ ] 3.4 Write menu system tests
  - Test menu expansion and collapse animations
  - Verify menu item interactions and navigation
  - Test auto-collapse functionality
  - _Requirements: 1.2, 1.5_

- [ ] 4. Enhance native accessibility service for quick scanning
  - Upgrade existing AccessibilityService with node tree traversal
  - Implement URL extraction using regex pattern matching
  - Add performance optimization for sub-2-second scanning
  - _Requirements: 2.3, 2.4, 2.5, 3.1, 3.2, 3.5_

- [ ] 4.1 Enhance accessibility service class
  - Extend existing LinkScannerAccessibilityService with advanced scanning
  - Implement performNodeTreeScan() method for comprehensive node traversal
  - Add extractUrlsFromNode() method with https?://[^\s]+ regex pattern
  - _Requirements: 2.3, 2.4, 3.1, 3.2_

- [ ] 4.2 Implement node tree traversal algorithm
  - Create recursive node scanning with depth-first traversal
  - Extract text and contentDescription from all accessible nodes
  - Implement URL detection and validation logic
  - _Requirements: 2.3, 3.2, 3.5_

- [ ] 4.3 Add performance optimization
  - Implement scanning timeout and cancellation mechanisms
  - Add node filtering to skip irrelevant UI elements
  - Optimize regex matching for better performance
  - _Requirements: 2.5, 3.5_

- [ ] 4.4 Create scan result communication
  - Implement MethodChannel communication for scan results
  - Create QuickScanResult data structure with URLs and metadata
  - Add error handling for accessibility service failures
  - _Requirements: 2.5, 3.4_

- [x] 5. Implement real-time browser monitoring
  - Add TYPE_VIEW_TEXT_CHANGED monitoring for browser applications
  - Create real-time URL detection and analysis
  - Implement browser-specific optimization and filtering
  - _Requirements: 4.1, 4.2, 4.3, 4.4, 4.5_

- [x] 5.1 Add text change monitoring
  - Implement enableTextChangeMonitoring() in AccessibilityService
  - Add TYPE_VIEW_TEXT_CHANGED event handling
  - Create real-time text analysis for URL detection
  - _Requirements: 4.1, 4.2_

- [x] 5.2 Create browser detection system
  - Implement browser app identification (Chrome, Firefox, Edge)
  - Add browser-specific URL extraction logic
  - Create filtering for relevant text changes only
  - _Requirements: 4.3, 4.4_

- [x] 5.3 Implement real-time security analysis
  - Add immediate URL checking when detected in browsers
  - Create non-blocking security analysis pipeline
  - Implement real-time threat notification system
  - _Requirements: 4.2, 4.5_

- [x] 5.4 Write browser monitoring tests
  - Test text change detection accuracy
  - Verify browser-specific URL extraction
  - Test real-time analysis performance
  - _Requirements: 4.1, 4.2, 4.5_

- [x] 6. Develop security analysis and warning system
  - Integrate local blacklist and Google Safe Browsing API
  - Implement threat detection and caching mechanisms
  - Create warning overlay with user decision handling
  - _Requirements: 5.1, 5.2, 5.3, 5.4, 5.5, 6.1, 6.2, 6.3, 6.4, 6.5_

- [x] 6.1 Create security analyzer service
  - Implement SecurityAnalyzer class with local and API checking
  - Add checkUrlSafety() method with dual-source validation
  - Create ThreatInfo data model with level and source information
  - _Requirements: 6.1, 6.2, 6.3_

- [x] 6.2 Implement local blacklist integration
  - Create local blacklist storage and management
  - Add fast local URL checking with hash-based lookup
  - Implement blacklist updates and synchronization
  - _Requirements: 6.1, 6.4_

- [x] 6.3 Add Google Safe Browsing API integration
  - Implement Google Safe Browsing API client
  - Add API request handling with proper error management
  - Create result caching to minimize API calls
  - _Requirements: 6.2, 6.3, 6.5_

- [x] 6.4 Create warning overlay system
  - Implement OverlayManager for full-screen warning display
  - Create warning dialog with threat information and user options
  - Add "Quay lại" and "Vẫn tiếp tục" action handling
  - _Requirements: 5.3, 5.4, 5.5_

- [x] 6.5 Implement bubble warning states
  - Add bubble color change to red with blinking animation
  - Create notification system for immediate threat alerts
  - Implement warning state management and recovery
  - _Requirements: 5.1, 5.2_

- [x] 6.6 Write security system tests
  - Test local blacklist accuracy and performance
  - Verify Google Safe Browsing API integration
  - Test warning overlay display and user interactions
  - _Requirements: 5.1, 5.3, 6.1, 6.2_

- [x] 7. Implement app monitoring and bubble visibility control
  - Create foreground app detection system
  - Add protected app filtering and bubble show/hide logic
  - Implement automatic bubble state management
  - _Requirements: 7.1, 7.2, 7.3, 7.4, 7.5_

- [x] 7.1 Create app monitoring service
  - Implement AppMonitor class for foreground app detection
  - Add getCurrentForegroundApp() method with package name detection
  - Create app change listener and callback system
  - _Requirements: 7.1, 7.2, 7.3_

- [x] 7.2 Implement protected app management
  - Create isProtectedApp() method with configurable app list
  - Add protected app configuration storage and management
  - Implement app list updates and synchronization
  - _Requirements: 7.1, 7.2, 7.5_

- [x] 7.3 Add automatic bubble control
  - Implement automatic show/hide based on foreground app
  - Create smooth bubble transitions between app switches
  - Add bubble position persistence across app changes
  - _Requirements: 7.1, 7.2, 7.4_

- [x] 7.4 Write app monitoring tests
  - Test foreground app detection accuracy
  - Verify protected app filtering logic
  - Test automatic bubble visibility control
  - _Requirements: 7.1, 7.2, 7.3_

- [x] 8. Create settings and history management
  - Implement bubble settings screen with customization options
  - Create blocked links history with detailed information
  - Add settings persistence and history management
  - _Requirements: 8.1, 8.2, 8.3, 8.4, 8.5_

- [x] 8.1 Create settings screen
  - Implement bubble settings UI with sensitivity, timing, and position controls
  - Add protected app selection and management interface
  - Create settings validation and persistence logic
  - _Requirements: 8.1, 8.2_

- [x] 8.2 Implement history management
  - Create blocked links history storage and retrieval
  - Add history display with time, app, and threat level information
  - Implement history filtering and search functionality
  - _Requirements: 8.3, 8.4_

- [x] 8.3 Add whitelist management
  - Create URL whitelist functionality for user exceptions
  - Add whitelist management interface in history screen
  - Implement whitelist integration with security analysis
  - _Requirements: 8.5_

- [x] 8.4 Write settings and history tests
  - Test settings persistence and validation
  - Verify history storage and retrieval accuracy
  - Test whitelist functionality and integration
  - _Requirements: 8.1, 8.3, 8.5_

- [x] 9. Integration testing and performance optimization
  - Conduct end-to-end testing of complete bubble system
  - Optimize performance for battery life and responsiveness
  - Implement final error handling and edge case management
  - _Requirements: All requirements_

- [x] 9.1 Perform end-to-end integration testing
  - Test complete user flow from bubble display to threat detection
  - Verify all gesture interactions and animations work smoothly
  - Test system behavior under various app switching scenarios
  - _Requirements: All requirements_

- [x] 9.2 Optimize system performance
  - Profile and optimize accessibility service performance
  - Reduce battery consumption and memory usage
  - Optimize animation performance for smooth 60fps experience
  - _Requirements: 2.5, 3.5, 4.5_

- [x] 9.3 Implement comprehensive error handling
  - Add graceful degradation for accessibility service failures
  - Implement fallback mechanisms for network and API errors
  - Create user-friendly error messages and recovery options
  - _Requirements: All error handling aspects_

- [x] 9.4 Write comprehensive system tests
  - Create integration tests covering all major user scenarios
  - Test system performance under load and stress conditions
  - Verify error handling and recovery mechanisms
  - _Requirements: All requirements_