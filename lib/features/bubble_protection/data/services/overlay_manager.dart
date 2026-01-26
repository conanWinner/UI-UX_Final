import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/models.dart';

/// Overlay manager for full-screen warning display and bubble management
class OverlayManager {
  static OverlayManager? _instance;
  static OverlayManager get instance => _instance ??= OverlayManager._();
  
  OverlayManager._();

  static const MethodChannel _methodChannel = MethodChannel('bubble_overlay');
  
  OverlayEntry? _warningOverlay;
  OverlayEntry? _bubbleOverlay;
  OverlayState? _overlayState;
  bool _isWarningVisible = false;
  bool _isBubbleVisible = false;
  
  // Callbacks
  VoidCallback? _onWarningDismissed;
  VoidCallback? _onContinuePressed;
  VoidCallback? _onGoBackPressed;

  /// Initialize overlay manager
  Future<void> initialize(OverlayState overlayState) async {
    _overlayState = overlayState;
    
    // Set up method channel for native overlay communication
    _methodChannel.setMethodCallHandler(_handleMethodCall);
  }

  /// Show full-screen warning overlay
  Future<void> showWarningOverlay({
    required ThreatInfo threatInfo,
    required VoidCallback onGoBack,
    required VoidCallback onContinue,
    VoidCallback? onDismissed,
  }) async {
    if (_isWarningVisible || _overlayState == null) return;

    _onGoBackPressed = onGoBack;
    _onContinuePressed = onContinue;
    _onWarningDismissed = onDismissed;

    _warningOverlay = OverlayEntry(
      builder: (context) => ThreatWarningOverlay(
        threatInfo: threatInfo,
        onGoBack: _handleGoBack,
        onContinue: _handleContinue,
        onDismissed: _handleWarningDismissed,
      ),
    );

    _overlayState!.insert(_warningOverlay!);
    _isWarningVisible = true;

    // Notify native layer about overlay state
    try {
      await _methodChannel.invokeMethod('showWarningOverlay', {
        'url': threatInfo.url,
        'threatLevel': threatInfo.level.name,
        'description': threatInfo.description,
      });
    } catch (e) {
      debugPrint('Error notifying native layer about warning overlay: $e');
    }
  }

  /// Hide warning overlay
  Future<void> hideWarningOverlay() async {
    if (!_isWarningVisible || _warningOverlay == null) return;

    _warningOverlay!.remove();
    _warningOverlay = null;
    _isWarningVisible = false;

    // Notify native layer
    try {
      await _methodChannel.invokeMethod('hideWarningOverlay');
    } catch (e) {
      debugPrint('Error notifying native layer about hiding warning overlay: $e');
    }
  }

  /// Show bubble overlay
  Future<void> showBubble({
    required Offset position,
    required BubbleState state,
    VoidCallback? onTap,
    VoidCallback? onLongPress,
    Function(Offset)? onDrag,
  }) async {
    if (_isBubbleVisible || _overlayState == null) return;

    _bubbleOverlay = OverlayEntry(
      builder: (context) => BubbleOverlayWidget(
        position: position,
        state: state,
        onTap: onTap,
        onLongPress: onLongPress,
        onDrag: onDrag,
      ),
    );

    _overlayState!.insert(_bubbleOverlay!);
    _isBubbleVisible = true;

    // Notify native layer
    try {
      await _methodChannel.invokeMethod('showBubble', {
        'x': position.dx,
        'y': position.dy,
        'state': state.name,
      });
    } catch (e) {
      debugPrint('Error notifying native layer about bubble: $e');
    }
  }

  /// Hide bubble overlay
  Future<void> hideBubble() async {
    if (!_isBubbleVisible || _bubbleOverlay == null) return;

    _bubbleOverlay!.remove();
    _bubbleOverlay = null;
    _isBubbleVisible = false;

    // Notify native layer
    try {
      await _methodChannel.invokeMethod('hideBubble');
    } catch (e) {
      debugPrint('Error notifying native layer about hiding bubble: $e');
    }
  }

  /// Update bubble state
  Future<void> updateBubbleState(BubbleState state) async {
    if (!_isBubbleVisible) return;

    // Update overlay if needed
    // Note: For state changes, we might need to rebuild the overlay
    // This is a simplified approach - in production, consider using a StatefulWidget
    
    try {
      await _methodChannel.invokeMethod('updateBubbleState', {
        'state': state.name,
      });
    } catch (e) {
      debugPrint('Error updating bubble state: $e');
    }
  }

  /// Update bubble position
  Future<void> updateBubblePosition(Offset position) async {
    if (!_isBubbleVisible) return;

    try {
      await _methodChannel.invokeMethod('updateBubblePosition', {
        'x': position.dx,
        'y': position.dy,
      });
    } catch (e) {
      debugPrint('Error updating bubble position: $e');
    }
  }

  /// Check if warning overlay is visible
  bool get isWarningVisible => _isWarningVisible;

  /// Check if bubble overlay is visible
  bool get isBubbleVisible => _isBubbleVisible;

  /// Handle method calls from native layer
  Future<dynamic> _handleMethodCall(MethodCall call) async {
    switch (call.method) {
      case 'onBubbleTapped':
        // Handle bubble tap from native layer
        break;
      case 'onBubbleLongPressed':
        // Handle bubble long press from native layer
        break;
      case 'onBubbleDragged':
        final args = call.arguments as Map<String, dynamic>;
        final x = args['x'] as double;
        final y = args['y'] as double;
        // Handle bubble drag from native layer
        break;
      case 'onWarningDismissed':
        await hideWarningOverlay();
        _onWarningDismissed?.call();
        break;
      default:
        throw PlatformException(
          code: 'UNIMPLEMENTED',
          message: 'Method ${call.method} not implemented',
        );
    }
  }

  /// Handle go back button press
  void _handleGoBack() {
    _onGoBackPressed?.call();
    hideWarningOverlay();
  }

  /// Handle continue button press
  void _handleContinue() {
    _onContinuePressed?.call();
    hideWarningOverlay();
  }

  /// Handle warning dismissed
  void _handleWarningDismissed() {
    hideWarningOverlay();
    _onWarningDismissed?.call();
  }

  /// Dispose resources
  void dispose() {
    hideWarningOverlay();
    hideBubble();
  }
}

/// Threat warning overlay widget
class ThreatWarningOverlay extends StatelessWidget {
  final ThreatInfo threatInfo;
  final VoidCallback onGoBack;
  final VoidCallback onContinue;
  final VoidCallback? onDismissed;

  const ThreatWarningOverlay({
    super.key,
    required this.threatInfo,
    required this.onGoBack,
    required this.onContinue,
    this.onDismissed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withOpacity(0.9),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Warning icon
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: _getThreatColor(threatInfo.level),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _getThreatIcon(threatInfo.level),
                  size: 60,
                  color: Colors.white,
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Title
              Text(
                _getThreatTitle(threatInfo.level),
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 16),
              
              // URL
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[800],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  threatInfo.url,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.white70,
                    fontFamily: 'monospace',
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Description
              Text(
                threatInfo.description,
                style: const TextStyle(
                  fontSize: 18,
                  color: Colors.white,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 16),
              
              // Threat source and confidence
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    threatInfo.source == ThreatSource.localBlacklist
                        ? Icons.storage
                        : Icons.cloud,
                    color: Colors.white70,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Nguồn: ${_getSourceName(threatInfo.source)} • '
                    'Độ tin cậy: ${(threatInfo.confidence * 100).toInt()}%',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 48),
              
              // Action buttons
              Column(
                children: [
                  // Go back button (primary)
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: onGoBack,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Quay lại',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Continue button (secondary)
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: OutlinedButton(
                      onPressed: onContinue,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red, width: 2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Vẫn tiếp tục (không khuyến khích)',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getThreatColor(ThreatLevel level) {
    switch (level) {
      case ThreatLevel.dangerous:
        return Colors.red;
      case ThreatLevel.warning:
        return Colors.orange;
      case ThreatLevel.safe:
        return Colors.green;
    }
  }

  IconData _getThreatIcon(ThreatLevel level) {
    switch (level) {
      case ThreatLevel.dangerous:
        return Icons.dangerous;
      case ThreatLevel.warning:
        return Icons.warning;
      case ThreatLevel.safe:
        return Icons.check_circle;
    }
  }

  String _getThreatTitle(ThreatLevel level) {
    switch (level) {
      case ThreatLevel.dangerous:
        return 'NGUY HIỂM!';
      case ThreatLevel.warning:
        return 'CẢNH BÁO!';
      case ThreatLevel.safe:
        return 'AN TOÀN';
    }
  }

  String _getSourceName(ThreatSource source) {
    switch (source) {
      case ThreatSource.localBlacklist:
        return 'Danh sách đen cục bộ';
      case ThreatSource.safeBrowsingApi:
        return 'Google Safe Browsing';
    }
  }
}

/// Bubble overlay widget
class BubbleOverlayWidget extends StatefulWidget {
  final Offset position;
  final BubbleState state;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Function(Offset)? onDrag;

  const BubbleOverlayWidget({
    super.key,
    required this.position,
    required this.state,
    this.onTap,
    this.onLongPress,
    this.onDrag,
  });

  @override
  State<BubbleOverlayWidget> createState() => _BubbleOverlayWidgetState();
}

class _BubbleOverlayWidgetState extends State<BubbleOverlayWidget>
    with TickerProviderStateMixin {
  late AnimationController _blinkController;
  late AnimationController _rotationController;
  late Animation<double> _blinkAnimation;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    
    // Blinking animation for warning state
    _blinkController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _blinkAnimation = Tween<double>(
      begin: 0.3,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _blinkController,
      curve: Curves.easeInOut,
    ));

    // Rotation animation for scanning state
    _rotationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _rotationAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(
      parent: _rotationController,
      curve: Curves.linear,
    ));

    _updateAnimations();
  }

  @override
  void didUpdateWidget(BubbleOverlayWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state) {
      _updateAnimations();
    }
  }

  void _updateAnimations() {
    switch (widget.state) {
      case BubbleState.warning:
        _blinkController.repeat(reverse: true);
        _rotationController.stop();
        break;
      case BubbleState.scanning:
        _rotationController.repeat();
        _blinkController.stop();
        break;
      default:
        _blinkController.stop();
        _rotationController.stop();
    }
  }

  @override
  void dispose() {
    _blinkController.dispose();
    _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: widget.position.dx - 30, // Center the bubble
      top: widget.position.dy - 30,
      child: GestureDetector(
        onTap: widget.onTap,
        onLongPress: widget.onLongPress,
        onPanUpdate: (details) {
          widget.onDrag?.call(details.globalPosition);
        },
        child: AnimatedBuilder(
          animation: Listenable.merge([_blinkAnimation, _rotationAnimation]),
          builder: (context, child) {
            return Transform.rotate(
              angle: widget.state == BubbleState.scanning
                  ? _rotationAnimation.value * 2 * 3.14159
                  : 0,
              child: Opacity(
                opacity: widget.state == BubbleState.warning
                    ? _blinkAnimation.value
                    : 1.0,
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: _getBubbleColor(widget.state),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(
                    _getBubbleIcon(widget.state),
                    color: Colors.white,
                    size: 30,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Color _getBubbleColor(BubbleState state) {
    switch (state) {
      case BubbleState.normal:
        return Colors.blue;
      case BubbleState.scanning:
        return Colors.orange;
      case BubbleState.warning:
        return Colors.red;
      case BubbleState.menuExpanded:
        return Colors.purple;
      case BubbleState.hidden:
        return Colors.transparent;
    }
  }

  IconData _getBubbleIcon(BubbleState state) {
    switch (state) {
      case BubbleState.normal:
        return Icons.shield;
      case BubbleState.scanning:
        return Icons.radar;
      case BubbleState.warning:
        return Icons.warning;
      case BubbleState.menuExpanded:
        return Icons.menu;
      case BubbleState.hidden:
        return Icons.visibility_off;
    }
  }
}

/// Threat information model
class ThreatInfo {
  final String url;
  final ThreatLevel level;
  final ThreatSource source;
  final String description;
  final double confidence;
  final DateTime timestamp;

  const ThreatInfo({
    required this.url,
    required this.level,
    required this.source,
    required this.description,
    required this.confidence,
    required this.timestamp,
  });
}

/// Threat level enumeration
enum ThreatLevel {
  safe,
  warning,
  dangerous,
}

/// Threat source enumeration
enum ThreatSource {
  localBlacklist,
  safeBrowsingApi,
}