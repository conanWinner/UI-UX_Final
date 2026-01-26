import 'package:flutter/foundation.dart';
import '../models/link_scanner_error.dart';

/// Service for handling graceful degradation when permissions are denied
class GracefulDegradationService {
  static GracefulDegradationService? _instance;
  static GracefulDegradationService get instance => _instance ??= GracefulDegradationService._();
  
  GracefulDegradationService._();

  // Current degradation state
  DegradationMode _currentMode = DegradationMode.fullFunctionality;
  final Set<String> _missingPermissions = {};
  final Map<String, DateTime> _permissionDenialTimes = {};
  
  // Fallback mechanisms
  bool _notificationFallbackEnabled = false;
  bool _offlineModeEnabled = false;
  bool _manualScanModeEnabled = false;

  /// Gets the current degradation mode
  DegradationMode get currentMode => _currentMode;

  /// Gets the list of missing permissions
  Set<String> get missingPermissions => Set.from(_missingPermissions);

  /// Checks if a specific permission is missing
  bool isPermissionMissing(String permission) {
    return _missingPermissions.contains(permission);
  }

  /// Records a permission denial and updates degradation mode
  void recordPermissionDenial(String permission) {
    _missingPermissions.add(permission);
    _permissionDenialTimes[permission] = DateTime.now();
    _updateDegradationMode();
    
    debugPrint('Permission denied: $permission. Current mode: $_currentMode');
  }

  /// Records that a permission has been granted
  void recordPermissionGranted(String permission) {
    _missingPermissions.remove(permission);
    _permissionDenialTimes.remove(permission);
    _updateDegradationMode();
    
    debugPrint('Permission granted: $permission. Current mode: $_currentMode');
  }

  /// Handles a LinkScannerError and determines appropriate degradation
  DegradationResponse handleError(LinkScannerError error) {
    switch (error) {
      case AccessibilityPermissionDenied():
        recordPermissionDenial('accessibility');
        return DegradationResponse(
          mode: DegradationMode.manualScanOnly,
          message: 'Link scanning switched to manual mode. You can still scan links by copying and pasting them.',
          fallbackActions: [
            FallbackAction.enableManualScan,
            FallbackAction.showPermissionPrompt,
          ],
        );

      case OverlayPermissionDenied():
        recordPermissionDenial('overlay');
        return DegradationResponse(
          mode: DegradationMode.notificationOnly,
          message: 'Safety warnings will be shown as notifications instead of overlays.',
          fallbackActions: [
            FallbackAction.enableNotificationFallback,
            FallbackAction.showPermissionPrompt,
          ],
        );

      case ServiceNotRunning():
      case ServiceCrashed():
        return DegradationResponse(
          mode: DegradationMode.offlineOnly,
          message: 'Using offline threat detection while service restarts.',
          fallbackActions: [
            FallbackAction.enableOfflineMode,
            FallbackAction.scheduleServiceRestart,
          ],
        );

      case NetworkError():
        return DegradationResponse(
          mode: DegradationMode.offlineOnly,
          message: 'Using offline threat detection due to network issues.',
          fallbackActions: [
            FallbackAction.enableOfflineMode,
            FallbackAction.showNetworkStatus,
          ],
        );

      case RateLimitExceeded():
        return DegradationResponse(
          mode: DegradationMode.reducedFunctionality,
          message: 'Scanning rate reduced to prevent overload.',
          fallbackActions: [
            FallbackAction.enableRateLimiting,
            FallbackAction.prioritizeDangerousLinks,
          ],
        );

      default:
        return DegradationResponse(
          mode: _currentMode,
          message: 'Continuing with current functionality.',
          fallbackActions: [],
        );
    }
  }

  /// Enables notification fallback when overlay permission is denied
  void enableNotificationFallback() {
    _notificationFallbackEnabled = true;
    debugPrint('Notification fallback enabled');
  }

  /// Disables notification fallback
  void disableNotificationFallback() {
    _notificationFallbackEnabled = false;
    debugPrint('Notification fallback disabled');
  }

  /// Checks if notification fallback is enabled
  bool get isNotificationFallbackEnabled => _notificationFallbackEnabled;

  /// Enables offline mode when network/service issues occur
  void enableOfflineMode() {
    _offlineModeEnabled = true;
    debugPrint('Offline mode enabled');
  }

  /// Disables offline mode
  void disableOfflineMode() {
    _offlineModeEnabled = false;
    debugPrint('Offline mode disabled');
  }

  /// Checks if offline mode is enabled
  bool get isOfflineModeEnabled => _offlineModeEnabled;

  /// Enables manual scan mode when accessibility permission is denied
  void enableManualScanMode() {
    _manualScanModeEnabled = true;
    debugPrint('Manual scan mode enabled');
  }

  /// Disables manual scan mode
  void disableManualScanMode() {
    _manualScanModeEnabled = false;
    debugPrint('Manual scan mode disabled');
  }

  /// Checks if manual scan mode is enabled
  bool get isManualScanModeEnabled => _manualScanModeEnabled;

  /// Gets available functionality based on current degradation mode
  AvailableFunctionality getAvailableFunctionality() {
    switch (_currentMode) {
      case DegradationMode.fullFunctionality:
        return const AvailableFunctionality(
          automaticScanning: true,
          overlayWarnings: true,
          notificationWarnings: true,
          manualScanning: true,
          offlineScanning: true,
          realTimeProtection: true,
        );

      case DegradationMode.notificationOnly:
        return const AvailableFunctionality(
          automaticScanning: true,
          overlayWarnings: false,
          notificationWarnings: true,
          manualScanning: true,
          offlineScanning: true,
          realTimeProtection: true,
        );

      case DegradationMode.manualScanOnly:
        return const AvailableFunctionality(
          automaticScanning: false,
          overlayWarnings: false,
          notificationWarnings: true,
          manualScanning: true,
          offlineScanning: true,
          realTimeProtection: false,
        );

      case DegradationMode.offlineOnly:
        return const AvailableFunctionality(
          automaticScanning: true,
          overlayWarnings: true,
          notificationWarnings: true,
          manualScanning: true,
          offlineScanning: true,
          realTimeProtection: false,
        );

      case DegradationMode.reducedFunctionality:
        return const AvailableFunctionality(
          automaticScanning: true,
          overlayWarnings: true,
          notificationWarnings: true,
          manualScanning: true,
          offlineScanning: true,
          realTimeProtection: true,
        );

      case DegradationMode.disabled:
        return const AvailableFunctionality(
          automaticScanning: false,
          overlayWarnings: false,
          notificationWarnings: false,
          manualScanning: true,
          offlineScanning: false,
          realTimeProtection: false,
        );
    }
  }

  /// Attempts to recover from degraded state
  Future<bool> attemptRecovery() async {
    bool recovered = false;

    // Try to recover permissions
    for (final permission in List.from(_missingPermissions)) {
      if (await _checkPermissionStatus(permission)) {
        recordPermissionGranted(permission);
        recovered = true;
      }
    }

    // Try to recover service functionality
    if (_currentMode == DegradationMode.offlineOnly) {
      if (await _checkServiceStatus()) {
        disableOfflineMode();
        recovered = true;
      }
    }

    if (recovered) {
      debugPrint('Recovery successful. New mode: $_currentMode');
    }

    return recovered;
  }

  /// Gets degradation status for UI display
  DegradationStatus getStatus() {
    return DegradationStatus(
      mode: _currentMode,
      missingPermissions: List.from(_missingPermissions),
      functionality: getAvailableFunctionality(),
      canRecover: _canAttemptRecovery(),
      lastDegradationTime: _getLastDegradationTime(),
    );
  }

  /// Resets degradation state (useful for testing)
  void reset() {
    _currentMode = DegradationMode.fullFunctionality;
    _missingPermissions.clear();
    _permissionDenialTimes.clear();
    _notificationFallbackEnabled = false;
    _offlineModeEnabled = false;
    _manualScanModeEnabled = false;
  }

  /// Updates the degradation mode based on current state
  void _updateDegradationMode() {
    if (_missingPermissions.contains('accessibility')) {
      _currentMode = DegradationMode.manualScanOnly;
    } else if (_missingPermissions.contains('overlay')) {
      _currentMode = DegradationMode.notificationOnly;
    } else if (_offlineModeEnabled) {
      _currentMode = DegradationMode.offlineOnly;
    } else {
      _currentMode = DegradationMode.fullFunctionality;
    }
  }

  /// Checks if we can attempt recovery
  bool _canAttemptRecovery() {
    return _missingPermissions.isNotEmpty || 
           _offlineModeEnabled || 
           _currentMode != DegradationMode.fullFunctionality;
  }

  /// Gets the time of the last degradation event
  DateTime? _getLastDegradationTime() {
    if (_permissionDenialTimes.isEmpty) return null;
    
    return _permissionDenialTimes.values
        .reduce((a, b) => a.isAfter(b) ? a : b);
  }

  /// Checks permission status (placeholder - would integrate with actual permission checking)
  Future<bool> _checkPermissionStatus(String permission) async {
    // This would integrate with actual permission checking logic
    // For now, return false to simulate permission still denied
    return false;
  }

  /// Checks service status (placeholder - would integrate with actual service checking)
  Future<bool> _checkServiceStatus() async {
    // This would integrate with actual service status checking
    // For now, return false to simulate service still down
    return false;
  }
}

/// Degradation modes representing different levels of functionality
enum DegradationMode {
  fullFunctionality,    // All features working
  notificationOnly,     // Overlays disabled, notifications only
  manualScanOnly,       // No automatic scanning, manual only
  offlineOnly,          // No network features, offline only
  reducedFunctionality, // Rate limited or partial features
  disabled,             // All features disabled
}

/// Response from degradation handling
class DegradationResponse {
  final DegradationMode mode;
  final String message;
  final List<FallbackAction> fallbackActions;

  const DegradationResponse({
    required this.mode,
    required this.message,
    required this.fallbackActions,
  });
}

/// Available fallback actions
enum FallbackAction {
  enableNotificationFallback,
  enableOfflineMode,
  enableManualScan,
  enableRateLimiting,
  prioritizeDangerousLinks,
  showPermissionPrompt,
  showNetworkStatus,
  scheduleServiceRestart,
}

/// Available functionality in current degradation mode
class AvailableFunctionality {
  final bool automaticScanning;
  final bool overlayWarnings;
  final bool notificationWarnings;
  final bool manualScanning;
  final bool offlineScanning;
  final bool realTimeProtection;

  const AvailableFunctionality({
    required this.automaticScanning,
    required this.overlayWarnings,
    required this.notificationWarnings,
    required this.manualScanning,
    required this.offlineScanning,
    required this.realTimeProtection,
  });

  /// Gets a list of available features
  List<String> get availableFeatures {
    final features = <String>[];
    
    if (automaticScanning) features.add('Automatic scanning');
    if (overlayWarnings) features.add('Overlay warnings');
    if (notificationWarnings) features.add('Notification warnings');
    if (manualScanning) features.add('Manual scanning');
    if (offlineScanning) features.add('Offline scanning');
    if (realTimeProtection) features.add('Real-time protection');
    
    return features;
  }

  /// Gets a list of unavailable features
  List<String> get unavailableFeatures {
    final features = <String>[];
    
    if (!automaticScanning) features.add('Automatic scanning');
    if (!overlayWarnings) features.add('Overlay warnings');
    if (!notificationWarnings) features.add('Notification warnings');
    if (!manualScanning) features.add('Manual scanning');
    if (!offlineScanning) features.add('Offline scanning');
    if (!realTimeProtection) features.add('Real-time protection');
    
    return features;
  }

  /// Converts to JSON for logging
  Map<String, dynamic> toJson() {
    return {
      'automaticScanning': automaticScanning,
      'overlayWarnings': overlayWarnings,
      'notificationWarnings': notificationWarnings,
      'manualScanning': manualScanning,
      'offlineScanning': offlineScanning,
      'realTimeProtection': realTimeProtection,
    };
  }
}

/// Current degradation status
class DegradationStatus {
  final DegradationMode mode;
  final List<String> missingPermissions;
  final AvailableFunctionality functionality;
  final bool canRecover;
  final DateTime? lastDegradationTime;

  const DegradationStatus({
    required this.mode,
    required this.missingPermissions,
    required this.functionality,
    required this.canRecover,
    this.lastDegradationTime,
  });

  /// Gets a user-friendly status message
  String get statusMessage {
    switch (mode) {
      case DegradationMode.fullFunctionality:
        return 'All link scanning features are working normally';
      case DegradationMode.notificationOnly:
        return 'Link scanning is active with notification warnings only';
      case DegradationMode.manualScanOnly:
        return 'Only manual link scanning is available';
      case DegradationMode.offlineOnly:
        return 'Using offline threat detection only';
      case DegradationMode.reducedFunctionality:
        return 'Link scanning is running with reduced performance';
      case DegradationMode.disabled:
        return 'Link scanning is currently disabled';
    }
  }

  /// Converts to JSON for logging
  Map<String, dynamic> toJson() {
    return {
      'mode': mode.name,
      'missingPermissions': missingPermissions,
      'functionality': functionality.toJson(),
      'canRecover': canRecover,
      'lastDegradationTime': lastDegradationTime?.toIso8601String(),
      'statusMessage': statusMessage,
    };
  }
}