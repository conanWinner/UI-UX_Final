import 'dart:async';
import 'dart:ui';
import 'package:flutter/foundation.dart';

import '../models/bubble_state.dart';
import '../models/bubble_configuration.dart';
import '../services/bubble_method_channel.dart';
import '../services/security_analyzer.dart';
import '../../../../features/home/data/services/text_scan_service.dart';
import '../../../../features/home/data/models/text_scan_result.dart';
import '../../presentation/widgets/bubble_scan_warning_dialog.dart';
import '../../../../core/services/bubble_scan_service.dart'; // For navigatorKey access

/// Controller for managing bubble state, animations, and interactions
class BubbleController extends ChangeNotifier {

  BubbleState _currentState = BubbleState.hidden;
  BubbleConfiguration _configuration = const BubbleConfiguration();
  
  /// Timer for tracking long press duration
  Timer? _longPressTimer;
  
  /// Whether the controller is initialized
  bool _isInitialized = false;
  
  /// Last known position of the bubble
  Offset _lastPosition = const Offset(50, 100);
  
  /// Whether bubble is currently visible
  bool _isVisible = false;

  /// Current bubble state
  BubbleState get currentState => _currentState;
  
  /// Current bubble configuration
  BubbleConfiguration get configuration => _configuration;
  
  /// Whether bubble is visible
  bool get isVisible => _isVisible;
  
  /// Whether controller is initialized
  bool get isInitialized => _isInitialized;
  
  /// Last known bubble position
  Offset get lastPosition => _lastPosition;

  /// Initialize the bubble controller
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      // Initialize method channel communication
      final success = await BubbleMethodChannel.initialize();
      if (!success) {
        throw Exception('Failed to initialize native bubble service');
      }
      
      _isInitialized = true;
      debugPrint('BubbleController initialized successfully');
    } catch (e) {
      debugPrint('Failed to initialize BubbleController: $e');
      rethrow;
    }
  }

  /// Show the bubble with current configuration
  Future<void> showBubble() async {
    if (!_isInitialized) {
      throw StateError('BubbleController not initialized');
    }
    
    if (!_configuration.isEnabled) {
      debugPrint('Bubble is disabled, not showing');
      return;
    }

    try {
      // Validate state transition
      if (!_currentState.canTransitionTo(BubbleState.normal)) {
        debugPrint('Invalid state transition from $_currentState to normal');
        return;
      }

      // Update state first
      _updateState(BubbleState.normal);
      
      // Call native method to show bubble
      final success = await BubbleMethodChannel.showBubble(
        position: _configuration.position,
        size: _configuration.size,
        color: _configuration.normalColor.value,
        opacity: _configuration.opacity,
      );
      
      if (!success) {
        throw Exception('Failed to show bubble on native side');
      }
      
      _isVisible = true;
      _lastPosition = _configuration.position;
      
      debugPrint('Bubble shown at position: ${_configuration.position}');
    } catch (e) {
      debugPrint('Failed to show bubble: $e');
      _updateState(BubbleState.hidden);
      _isVisible = false;
      rethrow;
    }
  }

  /// Hide the bubble
  Future<void> hideBubble() async {
    if (!_isInitialized) {
      throw StateError('BubbleController not initialized');
    }

    try {
      // Update state first
      _updateState(BubbleState.hidden);
      
      // Call native method to hide bubble
      final success = await BubbleMethodChannel.hideBubble();
      
      if (!success) {
        throw Exception('Failed to hide bubble on native side');
      }
      
      _isVisible = false;
      
      debugPrint('Bubble hidden');
    } catch (e) {
      debugPrint('Failed to hide bubble: $e');
      rethrow;
    }
  }

  /// Update bubble position
  Future<void> updatePosition(Offset newPosition) async {
    if (!_isInitialized || !_isVisible) return;

    try {
      // Update configuration with new position
      _configuration = _configuration.copyWith(position: newPosition);
      _lastPosition = newPosition;
      
      // Update native bubble position
      final success = await BubbleMethodChannel.updatePosition(newPosition);
      
      if (!success) {
        debugPrint('Failed to update bubble position on native side');
        return;
      }
      
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to update bubble position: $e');
    }
  }

  /// Update bubble configuration
  void updateConfiguration(BubbleConfiguration newConfiguration) {
    if (!newConfiguration.isValid) {
      throw ArgumentError('Invalid bubble configuration');
    }
    
    final oldConfiguration = _configuration;
    _configuration = newConfiguration;
    
    // If bubble is visible and position changed, update it
    if (_isVisible && oldConfiguration.position != newConfiguration.position) {
      updatePosition(newConfiguration.position);
    }
    
    notifyListeners();
  }

  /// Handle tap gesture on bubble
  void handleTapGesture() {
    if (!_isVisible || !_currentState.isInteractive) return;
    
    debugPrint('Bubble tap detected');
    
    // Cancel any ongoing long press
    _cancelLongPress();
    
    // Transition to menu expanded state
    if (_currentState.canTransitionTo(BubbleState.menuExpanded)) {
      _updateState(BubbleState.menuExpanded);
    }
  }

  /// Handle long press start
  void handleLongPressStart() {
    if (!_isVisible || !_currentState.isInteractive) return;
    
    debugPrint('Long press started');
    
    // Start timer for long press duration
    _longPressTimer = Timer(_configuration.longPressDuration, () {
      _handleLongPressComplete();
    });
  }

  /// Handle long press end (before completion)
  void handleLongPressEnd() {
    debugPrint('Long press ended');
    _cancelLongPress();
  }

  /// Handle completed long press (3 seconds)
  void _handleLongPressComplete() {
    if (!_isVisible || !_currentState.isInteractive) return;
    
    debugPrint('Long press completed - starting quick scan');
    
    // Transition to scanning state
    if (_currentState.canTransitionTo(BubbleState.scanning)) {
      _updateState(BubbleState.scanning);
      _performQuickScan();
    }
  }

  /// Perform quick scan operation - Flutter handles API calls
  Future<void> _performQuickScan() async {
    try {
      // Update bubble appearance for scanning
      await BubbleMethodChannel.updateBubbleState(
        state: 'scanning',
        color: _configuration.scanningColor.value,
      );
      
      // Step 1: Get content and links from native
      final scanResultMap = await BubbleMethodChannel.scanContentAndLinks();
      
      if (scanResultMap == null || scanResultMap['success'] != true) {
        debugPrint('┌─── [QUICK SCAN] ───');
        debugPrint('│ ❌ Không lấy được nội dung từ màn hình');
        debugPrint('└────────────────────');
        _resetToNormal();
        return;
      }
      
      final scannedUrls = (scanResultMap['urls'] as List?)?.cast<String>() ?? [];
      final textWithoutLinks = scanResultMap['textWithoutLinks'] as String? ?? '';
      
      debugPrint('');
      debugPrint('╔══════════════════════════════════════════');
      debugPrint('║ [QUICK SCAN] Bắt đầu quét');
      debugPrint('║ URLs tìm thấy : ${scannedUrls.length}');
      for (final url in scannedUrls) {
        debugPrint('║   🔗 $url');
      }
      debugPrint('║ Text length    : ${textWithoutLinks.trim().length} ký tự');
      if (textWithoutLinks.trim().length >= 10) {
        final preview = textWithoutLinks.trim().length > 100
            ? '${textWithoutLinks.trim().substring(0, 100)}...'
            : textWithoutLinks.trim();
        debugPrint('║   📝 "$preview"');
      }
      debugPrint('╚══════════════════════════════════════════');
      
      if (scannedUrls.isEmpty && textWithoutLinks.trim().length < 10) {
        debugPrint('│ ⚠️ Không đủ nội dung để quét');
        _resetToNormal();
        return;
      }

      // Step 2: Check URLs and Text concurrently
      final analyzer = SecurityAnalyzer.instance;
      final textScanner = TextScanService.create();
      
      final urlResults = <ThreatInfo>[];
      TextScanResult? textResult;
      
      final List<Future<void>> tasks = [];

      // 2a. Task for URLs
      if (scannedUrls.isNotEmpty) {
        tasks.add(() async {
          for (final url in scannedUrls) {
            try {
              debugPrint('');
              debugPrint('┌─── [URL API] REQUEST ───');
              debugPrint('│ URL: $url');
              
              final result = await analyzer.checkUrlSafety(url);
              urlResults.add(result);
              
              debugPrint('│ ✅ RESPONSE:');
              debugPrint('│   Level      : ${result.level.name}');
              debugPrint('│   Source     : ${result.source.name}');
              debugPrint('│   Confidence : ${result.confidence}');
              debugPrint('│   Description: ${result.description}');
              debugPrint('└──────────────────────────');
            } catch (e) {
              debugPrint('│ ❌ ERROR: $e');
              debugPrint('└──────────────────────────');
            }
          }
        }());
      }

      // 2b. Task for Text
      if (textWithoutLinks.trim().length >= 10) {
        tasks.add(() async {
          try {
            // TextScanService đã có logging riêng cho request/response
            textResult = await textScanner.scanText(textWithoutLinks);
          } catch (e) {
            debugPrint('┌─── [TEXT API] ERROR ───');
            debugPrint('│ $e');
            debugPrint('└───────────────────────');
          }
        }());
      }

      // Wait for all checks to complete
      await Future.wait(tasks);
      
      // Step 3: Summarize results
      final dangerousUrls = urlResults.where((r) => r.isDangerous).toList();
      final warningUrls = urlResults.where((r) => r.isWarning).toList();
      final safeUrls = urlResults.where((r) => r.isSafe).toList();
      
      final hasDangerousUrl = dangerousUrls.isNotEmpty;
      final hasWarningUrl = warningUrls.isNotEmpty;
      final hasDangerousText = textResult != null && !textResult!.isSafe;

      debugPrint('');
      debugPrint('╔══════════════════════════════════════════');
      debugPrint('║ [QUICK SCAN] KẾT QUẢ TỔNG HỢP');
      debugPrint('║──────────────────────────────────────────');
      if (urlResults.isNotEmpty) {
        debugPrint('║ 🔗 URL: ${safeUrls.length} safe, ${warningUrls.length} warning, ${dangerousUrls.length} dangerous');
      } else {
        debugPrint('║ 🔗 URL: không có');
      }
      if (textResult != null) {
        debugPrint('║ 📝 TEXT: ${textResult!.isSafe ? "✅ An toàn" : "🚨 ${textResult!.label}"}');
      } else {
        debugPrint('║ 📝 TEXT: không quét (quá ngắn hoặc không có)');
      }
      debugPrint('║──────────────────────────────────────────');
      debugPrint('║ ➡️  VERDICT: ${(hasDangerousUrl || hasWarningUrl || hasDangerousText) ? "⚠️ CÓ MỐI ĐE DỌA" : "✅ AN TOÀN"}');
      debugPrint('╚══════════════════════════════════════════');

      // Show warning if any threats found
      if (hasDangerousUrl || hasWarningUrl || hasDangerousText) {
        await showWarning();
        // Popup được hiển thị bởi ScanResultPopup native (WindowManager overlay)
        // không show Flutter dialog ở đây vì app có thể đang ở background
      }
      
      _resetToNormal();
      
    } catch (e) {
      debugPrint('❌ [QUICK SCAN] Exception: $e');
      _resetToNormal();
    }
  }

  void _resetToNormal() {
    _updateState(BubbleState.normal);
    BubbleMethodChannel.updateBubbleState(
      state: 'normal',
      color: _configuration.normalColor.value,
    ).catchError((e) => debugPrint('Failed to reset bubble state: $e'));
  }

  /// Show warning state
  Future<void> showWarning() async {
    if (!_isVisible) return;
    
    try {
      _updateState(BubbleState.warning);
      
      // Update bubble appearance for warning
      await BubbleMethodChannel.updateBubbleState(
        state: 'warning',
        color: _configuration.warningColor.value,
      );
      
      debugPrint('Bubble warning state activated');
    } catch (e) {
      debugPrint('Failed to show warning state: $e');
    }
  }

  /// Clear warning state and return to normal
  Future<void> clearWarning() async {
    if (_currentState != BubbleState.warning) return;
    
    try {
      _updateState(BubbleState.normal);
      
      // Update bubble appearance back to normal
      await BubbleMethodChannel.updateBubbleState(
        state: 'normal',
        color: _configuration.normalColor.value,
      );
      
      debugPrint('Bubble warning state cleared');
    } catch (e) {
      debugPrint('Failed to clear warning state: $e');
    }
  }

  /// Collapse expanded menu
  void collapseMenu() {
    if (_currentState == BubbleState.menuExpanded) {
      _updateState(BubbleState.normal);
    }
  }

  /// Update bubble state with validation
  void _updateState(BubbleState newState) {
    if (_currentState == newState) return;
    
    if (!_currentState.canTransitionTo(newState)) {
      debugPrint('Invalid state transition from $_currentState to $newState');
      return;
    }
    
    final oldState = _currentState;
    _currentState = newState;
    
    debugPrint('Bubble state changed: $oldState -> $newState');
    notifyListeners();
  }

  /// Cancel ongoing long press timer
  void _cancelLongPress() {
    _longPressTimer?.cancel();
    _longPressTimer = null;
  }

  @override
  void dispose() {
    _cancelLongPress();
    super.dispose();
  }
}