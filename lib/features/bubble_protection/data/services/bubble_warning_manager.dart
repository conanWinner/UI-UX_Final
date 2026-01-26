import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../models/models.dart';
import 'overlay_manager.dart';

/// Bubble warning manager for immediate threat alerts and state management
class BubbleWarningManager {
  static BubbleWarningManager? _instance;
  static BubbleWarningManager get instance => _instance ??= BubbleWarningManager._();
  
  BubbleWarningManager._();

  final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();
  
  BubbleState _currentState = BubbleState.hidden;
  Timer? _blinkTimer;
  Timer? _warningTimer;
  bool _isInitialized = false;
  
  // Warning state management
  ThreatInfo? _currentThreat;
  DateTime? _warningStartTime;
  int _warningCount = 0;
  
  // Callbacks
  Function(BubbleState)? _onStateChanged;
  Function(ThreatInfo)? _onThreatDetected;
  VoidCallback? _onWarningDismissed;

  /// Initialize the warning manager
  Future<void> initialize({
    Function(BubbleState)? onStateChanged,
    Function(ThreatInfo)? onThreatDetected,
    VoidCallback? onWarningDismissed,
  }) async {
    if (_isInitialized) return;
    
    _onStateChanged = onStateChanged;
    _onThreatDetected = onThreatDetected;
    _onWarningDismissed = onWarningDismissed;
    
    await _initializeNotifications();
    _isInitialized = true;
  }

  /// Trigger warning state for detected threat
  Future<void> triggerWarning(ThreatInfo threatInfo) async {
    if (!_isInitialized) {
      await initialize();
    }

    _currentThreat = threatInfo;
    _warningStartTime = DateTime.now();
    _warningCount++;

    // Change bubble to warning state with blinking animation
    await _setBubbleState(BubbleState.warning);
    
    // Start blinking animation
    _startBlinkingAnimation();
    
    // Send immediate notification
    await _sendThreatNotification(threatInfo);
    
    // Notify listeners
    _onThreatDetected?.call(threatInfo);
    
    // Auto-dismiss warning after 30 seconds if not handled
    _warningTimer?.cancel();
    _warningTimer = Timer(const Duration(seconds: 30), () {
      dismissWarning();
    });
  }

  /// Dismiss current warning
  Future<void> dismissWarning() async {
    _currentThreat = null;
    _warningStartTime = null;
    
    // Stop blinking animation
    _stopBlinkingAnimation();
    
    // Return to normal state
    await _setBubbleState(BubbleState.normal);
    
    // Cancel warning timer
    _warningTimer?.cancel();
    
    // Notify listeners
    _onWarningDismissed?.call();
  }

  /// Set bubble state
  Future<void> setBubbleState(BubbleState state) async {
    await _setBubbleState(state);
  }

  /// Get current bubble state
  BubbleState get currentState => _currentState;

  /// Get current threat information
  ThreatInfo? get currentThreat => _currentThreat;

  /// Get warning statistics
  WarningStatistics getWarningStatistics() {
    return WarningStatistics(
      totalWarnings: _warningCount,
      currentWarning: _currentThreat,
      warningStartTime: _warningStartTime,
      isWarningActive: _currentState == BubbleState.warning,
    );
  }

  /// Check if warning is currently active
  bool get isWarningActive => _currentState == BubbleState.warning;

  /// Get warning duration if active
  Duration? get warningDuration {
    if (_warningStartTime == null) return null;
    return DateTime.now().difference(_warningStartTime!);
  }

  /// Set bubble state and notify listeners
  Future<void> _setBubbleState(BubbleState state) async {
    if (_currentState == state) return;
    
    final previousState = _currentState;
    _currentState = state;
    
    // Update overlay manager
    try {
      await OverlayManager.instance.updateBubbleState(state);
    } catch (e) {
      debugPrint('Error updating bubble state in overlay manager: $e');
    }
    
    // Notify listeners
    _onStateChanged?.call(state);
    
    debugPrint('Bubble state changed from ${previousState.name} to ${state.name}');
  }

  /// Start blinking animation for warning state
  void _startBlinkingAnimation() {
    _stopBlinkingAnimation(); // Stop any existing animation
    
    _blinkTimer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      if (_currentState != BubbleState.warning) {
        timer.cancel();
        return;
      }
      
      // The actual blinking animation is handled in the overlay widget
      // This timer is for coordination and can trigger additional effects
    });
  }

  /// Stop blinking animation
  void _stopBlinkingAnimation() {
    _blinkTimer?.cancel();
    _blinkTimer = null;
  }

  /// Initialize notification system
  Future<void> _initializeNotifications() async {
    try {
      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
      
      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );
      
      await _notificationsPlugin.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );
      
      // Request permissions
      await _requestNotificationPermissions();
    } catch (e) {
      debugPrint('Error initializing notifications: $e');
    }
  }

  /// Request notification permissions
  Future<void> _requestNotificationPermissions() async {
    try {
      await _notificationsPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    } catch (e) {
      debugPrint('Error requesting notification permissions: $e');
    }
  }

  /// Send threat notification
  Future<void> _sendThreatNotification(ThreatInfo threatInfo) async {
    try {
      const androidDetails = AndroidNotificationDetails(
        'threat_alerts',
        'Threat Alerts',
        channelDescription: 'Notifications for detected security threats',
        importance: Importance.high,
        priority: Priority.high,
        showWhen: true,
        enableVibration: true,
        playSound: true,
        icon: '@drawable/ic_shield',
        color: Color(0xFFFF0000), // Red color for danger
      );
      
      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        sound: 'default',
      );
      
      const notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );
      
      final title = _getNotificationTitle(threatInfo.level);
      final body = _getNotificationBody(threatInfo);
      
      await _notificationsPlugin.show(
        threatInfo.hashCode, // Use threat info hash as ID
        title,
        body,
        notificationDetails,
        payload: threatInfo.url,
      );
    } catch (e) {
      debugPrint('Error sending threat notification: $e');
    }
  }

  /// Get notification title based on threat level
  String _getNotificationTitle(ThreatLevel level) {
    switch (level) {
      case ThreatLevel.dangerous:
        return '🚨 NGUY HIỂM - Link độc hại phát hiện!';
      case ThreatLevel.warning:
        return '⚠️ CẢNH BÁO - Link đáng ngờ phát hiện!';
      case ThreatLevel.safe:
        return '✅ AN TOÀN - Link đã được kiểm tra';
    }
  }

  /// Get notification body
  String _getNotificationBody(ThreatInfo threatInfo) {
    final domain = _extractDomain(threatInfo.url);
    final source = threatInfo.source == ThreatSource.localBlacklist 
        ? 'Danh sách đen' 
        : 'Google Safe Browsing';
    
    return 'Phát hiện mối đe dọa tại $domain\n'
           'Nguồn: $source\n'
           'Nhấn để xem chi tiết';
  }

  /// Extract domain from URL
  String _extractDomain(String url) {
    try {
      final uri = Uri.parse(url);
      return uri.host;
    } catch (e) {
      return url;
    }
  }

  /// Handle notification tap
  void _onNotificationTapped(NotificationResponse response) {
    final payload = response.payload;
    if (payload != null && _currentThreat?.url == payload) {
      // Show warning overlay for the current threat
      if (_currentThreat != null) {
        OverlayManager.instance.showWarningOverlay(
          threatInfo: _currentThreat!,
          onGoBack: () {
            dismissWarning();
          },
          onContinue: () {
            dismissWarning();
            // User chose to continue despite warning
          },
        );
      }
    }
  }

  /// Dispose resources
  void dispose() {
    _blinkTimer?.cancel();
    _warningTimer?.cancel();
    _currentThreat = null;
    _warningStartTime = null;
  }
}

/// Enhanced bubble warning state manager with recovery mechanisms
class BubbleWarningStateManager {
  static BubbleWarningStateManager? _instance;
  static BubbleWarningStateManager get instance => _instance ??= BubbleWarningStateManager._();
  
  BubbleWarningStateManager._();

  final Map<String, WarningSession> _activeSessions = {};
  final List<WarningEvent> _warningHistory = [];
  Timer? _recoveryTimer;
  
  /// Start warning session for a threat
  Future<String> startWarningSession(ThreatInfo threatInfo) async {
    final sessionId = _generateSessionId();
    final session = WarningSession(
      id: sessionId,
      threatInfo: threatInfo,
      startTime: DateTime.now(),
      state: WarningSessionState.active,
    );
    
    _activeSessions[sessionId] = session;
    
    // Record warning event
    _warningHistory.add(WarningEvent(
      sessionId: sessionId,
      threatInfo: threatInfo,
      timestamp: DateTime.now(),
      action: WarningAction.triggered,
    ));
    
    // Trigger warning in bubble manager
    await BubbleWarningManager.instance.triggerWarning(threatInfo);
    
    // Start recovery timer
    _startRecoveryTimer(sessionId);
    
    return sessionId;
  }

  /// End warning session
  Future<void> endWarningSession(String sessionId, WarningAction action) async {
    final session = _activeSessions[sessionId];
    if (session == null) return;
    
    session.endTime = DateTime.now();
    session.state = WarningSessionState.resolved;
    
    // Record resolution event
    _warningHistory.add(WarningEvent(
      sessionId: sessionId,
      threatInfo: session.threatInfo,
      timestamp: DateTime.now(),
      action: action,
    ));
    
    // Dismiss warning
    await BubbleWarningManager.instance.dismissWarning();
    
    // Remove from active sessions
    _activeSessions.remove(sessionId);
  }

  /// Get active warning sessions
  List<WarningSession> getActiveSessions() {
    return _activeSessions.values.toList();
  }

  /// Get warning history
  List<WarningEvent> getWarningHistory({int? limit}) {
    final history = List<WarningEvent>.from(_warningHistory);
    history.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    
    if (limit != null && limit > 0) {
      return history.take(limit).toList();
    }
    
    return history;
  }

  /// Get warning statistics
  WarningSessionStatistics getStatistics() {
    final now = DateTime.now();
    final last24Hours = now.subtract(const Duration(hours: 24));
    
    final recentWarnings = _warningHistory
        .where((event) => event.timestamp.isAfter(last24Hours))
        .toList();
    
    final dangerousCount = recentWarnings
        .where((event) => event.threatInfo.level == ThreatLevel.dangerous)
        .length;
    
    final warningCount = recentWarnings
        .where((event) => event.threatInfo.level == ThreatLevel.warning)
        .length;
    
    return WarningSessionStatistics(
      totalSessions: _warningHistory.length,
      activeSessions: _activeSessions.length,
      recentWarnings24h: recentWarnings.length,
      dangerousThreats24h: dangerousCount,
      warningThreats24h: warningCount,
    );
  }

  /// Start recovery timer for automatic session cleanup
  void _startRecoveryTimer(String sessionId) {
    _recoveryTimer?.cancel();
    _recoveryTimer = Timer(const Duration(minutes: 5), () {
      // Auto-resolve session if still active after 5 minutes
      if (_activeSessions.containsKey(sessionId)) {
        endWarningSession(sessionId, WarningAction.autoResolved);
      }
    });
  }

  /// Generate unique session ID
  String _generateSessionId() {
    return 'warning_${DateTime.now().millisecondsSinceEpoch}_${_activeSessions.length}';
  }

  /// Clear old warning history (keep last 1000 entries)
  void cleanupHistory() {
    if (_warningHistory.length > 1000) {
      _warningHistory.removeRange(0, _warningHistory.length - 1000);
    }
  }

  /// Dispose resources
  void dispose() {
    _recoveryTimer?.cancel();
    _activeSessions.clear();
  }
}

/// Warning statistics model
class WarningStatistics {
  final int totalWarnings;
  final ThreatInfo? currentWarning;
  final DateTime? warningStartTime;
  final bool isWarningActive;

  const WarningStatistics({
    required this.totalWarnings,
    required this.currentWarning,
    required this.warningStartTime,
    required this.isWarningActive,
  });
}

/// Warning session model
class WarningSession {
  final String id;
  final ThreatInfo threatInfo;
  final DateTime startTime;
  DateTime? endTime;
  WarningSessionState state;

  WarningSession({
    required this.id,
    required this.threatInfo,
    required this.startTime,
    required this.state,
    this.endTime,
  });

  Duration get duration {
    final end = endTime ?? DateTime.now();
    return end.difference(startTime);
  }
}

/// Warning session state
enum WarningSessionState {
  active,
  resolved,
  expired,
}

/// Warning event model
class WarningEvent {
  final String sessionId;
  final ThreatInfo threatInfo;
  final DateTime timestamp;
  final WarningAction action;

  const WarningEvent({
    required this.sessionId,
    required this.threatInfo,
    required this.timestamp,
    required this.action,
  });
}

/// Warning action enumeration
enum WarningAction {
  triggered,
  userDismissed,
  userContinued,
  autoResolved,
  systemError,
}

/// Warning session statistics
class WarningSessionStatistics {
  final int totalSessions;
  final int activeSessions;
  final int recentWarnings24h;
  final int dangerousThreats24h;
  final int warningThreats24h;

  const WarningSessionStatistics({
    required this.totalSessions,
    required this.activeSessions,
    required this.recentWarnings24h,
    required this.dangerousThreats24h,
    required this.warningThreats24h,
  });

  Map<String, dynamic> toJson() {
    return {
      'totalSessions': totalSessions,
      'activeSessions': activeSessions,
      'recentWarnings24h': recentWarnings24h,
      'dangerousThreats24h': dangerousThreats24h,
      'warningThreats24h': warningThreats24h,
    };
  }
}