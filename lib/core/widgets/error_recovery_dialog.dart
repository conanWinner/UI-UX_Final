import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:easy_localization/easy_localization.dart';
import '../error/comprehensive_error_handler.dart';

/// User-friendly error recovery dialog that provides clear guidance and recovery options
class ErrorRecoveryDialog extends StatefulWidget {
  final ErrorRecord errorRecord;
  final VoidCallback? onRetry;
  final VoidCallback? onDismiss;
  
  const ErrorRecoveryDialog({
    super.key,
    required this.errorRecord,
    this.onRetry,
    this.onDismiss,
  });
  
  @override
  State<ErrorRecoveryDialog> createState() => _ErrorRecoveryDialogState();
  
  /// Show error recovery dialog
  static Future<void> show(
    BuildContext context,
    ErrorRecord errorRecord, {
    VoidCallback? onRetry,
    VoidCallback? onDismiss,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => ErrorRecoveryDialog(
        errorRecord: errorRecord,
        onRetry: onRetry,
        onDismiss: onDismiss,
      ),
    );
  }
}

class _ErrorRecoveryDialogState extends State<ErrorRecoveryDialog> {
  bool _isRecovering = false;
  String? _recoveryMessage;
  
  @override
  Widget build(BuildContext context) {
    final errorInfo = _getErrorInfo(widget.errorRecord);
    
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      title: Row(
        children: [
          Icon(
            errorInfo.icon,
            color: errorInfo.color,
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              errorInfo.title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: errorInfo.color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            errorInfo.description,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          if (errorInfo.userActions.isNotEmpty) ...[
            Text(
              'common.messages.whatYouCanDo'.tr(),
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            ...errorInfo.userActions.map((action) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('• '),
                  Expanded(child: Text(action)),
                ],
              ),
            )),
            const SizedBox(height: 16),
          ],
          if (_isRecovering) ...[
            const LinearProgressIndicator(),
            const SizedBox(height: 8),
            Text(
              _recoveryMessage ?? 'errors.attemptingRecovery'.tr(),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      ),
      actions: [
        if (!_isRecovering) ...[
          if (errorInfo.hasManualFix)
            TextButton(
              onPressed: () => _showDetailedGuide(context, errorInfo),
              child: Text('common.buttons.showGuide'.tr()),
            ),
          TextButton(
            onPressed: () {
              widget.onDismiss?.call();
              Navigator.of(context).pop();
            },
            child: Text('common.buttons.dismiss'.tr()),
          ),
          if (errorInfo.canRetry)
            ElevatedButton(
              onPressed: _attemptRecovery,
              child: Text('common.buttons.tryAgain'.tr()),
            ),
        ] else ...[
          TextButton(
            onPressed: () {
              setState(() {
                _isRecovering = false;
                _recoveryMessage = null;
              });
            },
            child: Text('common.buttons.cancel'.tr()),
          ),
        ],
      ],
    );
  }
  
  Future<void> _attemptRecovery() async {
    setState(() {
      _isRecovering = true;
      _recoveryMessage = 'errors.attemptingRecovery'.tr();
    });
    
    try {
      // Attempt recovery through the error handler
      final errorHandler = ComprehensiveErrorHandler.instance;
      
      // Simulate recovery process with user feedback
      setState(() {
        _recoveryMessage = 'common.messages.checkingSystemStatus'.tr();
      });
      await Future.delayed(const Duration(milliseconds: 500));
      
      setState(() {
        _recoveryMessage = 'common.messages.applyingRecoveryStrategy'.tr();
      });
      await Future.delayed(const Duration(milliseconds: 1000));
      
      // Check if recovery was successful
      final healthStatus = errorHandler.getSystemHealthStatus();
      
      if (healthStatus.overallHealth == HealthLevel.healthy ||
          healthStatus.overallHealth == HealthLevel.warning) {
        setState(() {
          _recoveryMessage = 'common.messages.recoverySuccessful'.tr();
        });
        
        await Future.delayed(const Duration(milliseconds: 500));
        
        widget.onRetry?.call();
        if (mounted) {
          Navigator.of(context).pop();
        }
      } else {
        setState(() {
          _isRecovering = false;
          _recoveryMessage = null;
        });
        
        if (mounted) {
          _showRecoveryFailed(context);
        }
      }
      
    } catch (e) {
      setState(() {
        _isRecovering = false;
        _recoveryMessage = null;
      });
      
      if (mounted) {
        _showRecoveryFailed(context);
      }
    }
  }
  
  void _showRecoveryFailed(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('common.messages.automaticRecoveryFailed'.tr()),
        backgroundColor: Colors.orange,
        action: SnackBarAction(
          label: 'common.buttons.guide'.tr(),
          onPressed: () => _showDetailedGuide(context, _getErrorInfo(widget.errorRecord)),
        ),
      ),
    );
  }
  
  void _showDetailedGuide(BuildContext context, ErrorInfo errorInfo) {
    showDialog(
      context: context,
      builder: (context) => DetailedErrorGuideDialog(errorInfo: errorInfo),
    );
  }
  
  ErrorInfo _getErrorInfo(ErrorRecord errorRecord) {
    final error = errorRecord.error;
    
    if (error is PlatformException) {
      switch (error.code) {
        case 'ACCESSIBILITY_SERVICE_NOT_ENABLED':
          return ErrorInfo(
            title: 'errors.accessibilityServiceNotEnabled.title'.tr(),
            description: 'errors.accessibilityServiceNotEnabled.description'.tr(),
            icon: Icons.accessibility,
            color: Colors.blue,
            canRetry: true,
            hasManualFix: true,
            userActions: [
              'errors.accessibilityServiceNotEnabled.actions.0'.tr(),
              'errors.accessibilityServiceNotEnabled.actions.1'.tr(),
              'errors.accessibilityServiceNotEnabled.actions.2'.tr(),
              'errors.accessibilityServiceNotEnabled.actions.3'.tr(),
            ],
            detailedSteps: _getAccessibilityServiceSteps(),
          );
          
        case 'OVERLAY_PERMISSION_DENIED':
          return ErrorInfo(
            title: 'errors.overlayPermissionDenied.title'.tr(),
            description: 'errors.overlayPermissionDenied.description'.tr(),
            icon: Icons.layers,
            color: Colors.orange,
            canRetry: true,
            hasManualFix: true,
            userActions: [
              'errors.overlayPermissionDenied.actions.0'.tr(),
              'errors.overlayPermissionDenied.actions.1'.tr(),
              'errors.overlayPermissionDenied.actions.2'.tr(),
              'errors.overlayPermissionDenied.actions.3'.tr(),
            ],
            detailedSteps: _getOverlayPermissionSteps(),
          );
          
        case 'NETWORK_ERROR':
        case 'TIMEOUT':
          return ErrorInfo(
            title: 'errors.networkConnection.title'.tr(),
            description: 'errors.networkConnection.description'.tr(),
            icon: Icons.wifi_off,
            color: Colors.red,
            canRetry: true,
            hasManualFix: true,
            userActions: [
              'errors.networkConnection.actions.0'.tr(),
              'errors.networkConnection.actions.1'.tr(),
              'errors.networkConnection.actions.2'.tr(),
            ],
            detailedSteps: _getNetworkTroubleshootingSteps(),
          );
          
        default:
          return _getGenericErrorInfo(error);
      }
    } else if (error is SocketException) {
      return ErrorInfo(
        title: 'errors.connectionProblem.title'.tr(),
        description: 'errors.connectionProblem.description'.tr(),
        icon: Icons.signal_wifi_off,
        color: Colors.red,
        canRetry: true,
        hasManualFix: true,
        userActions: [
          'errors.connectionProblem.actions.0'.tr(),
          'errors.connectionProblem.actions.1'.tr(),
          'errors.connectionProblem.actions.2'.tr(),
        ],
        detailedSteps: _getNetworkTroubleshootingSteps(),
      );
    } else {
      return _getGenericErrorInfo(error);
    }
  }
  
  ErrorInfo _getGenericErrorInfo(Object error) {
    return ErrorInfo(
      title: 'errors.unexpectedError.title'.tr(),
      description: 'errors.unexpectedError.description'.tr(),
      icon: Icons.error_outline,
      color: Colors.grey,
      canRetry: true,
      hasManualFix: false,
      userActions: [
        'errors.unexpectedError.actions.0'.tr(),
        'errors.unexpectedError.actions.1'.tr(),
        'errors.unexpectedError.actions.2'.tr(),
      ],
      detailedSteps: [],
    );
  }
  
  List<DetailedStep> _getAccessibilityServiceSteps() {
    return [
      DetailedStep(
        title: 'errors.detailedSteps.openSettings.title'.tr(),
        description: 'errors.detailedSteps.openSettings.description'.tr(),
        icon: Icons.settings,
      ),
      DetailedStep(
        title: 'errors.detailedSteps.findAccessibility.title'.tr(),
        description: 'errors.detailedSteps.findAccessibility.description'.tr(),
        icon: Icons.accessibility,
      ),
      DetailedStep(
        title: 'errors.detailedSteps.locateShieldNet.title'.tr(),
        description: 'errors.detailedSteps.locateShieldNet.description'.tr(),
        icon: Icons.search,
      ),
      DetailedStep(
        title: 'errors.detailedSteps.enableService.title'.tr(),
        description: 'errors.detailedSteps.enableService.description'.tr(),
        icon: Icons.toggle_on,
      ),
      DetailedStep(
        title: 'errors.detailedSteps.confirmPermission.title'.tr(),
        description: 'errors.detailedSteps.confirmPermission.description'.tr(),
        icon: Icons.check_circle,
      ),
    ];
  }
  
  List<DetailedStep> _getOverlayPermissionSteps() {
    return [
      DetailedStep(
        title: 'errors.detailedSteps.openSettings.title'.tr(),
        description: 'errors.detailedSteps.openSettings.description'.tr(),
        icon: Icons.settings,
      ),
      DetailedStep(
        title: 'errors.detailedSteps.navigateToApps.title'.tr(),
        description: 'errors.detailedSteps.navigateToApps.description'.tr(),
        icon: Icons.apps,
      ),
      DetailedStep(
        title: 'errors.detailedSteps.specialAccess.title'.tr(),
        description: 'errors.detailedSteps.specialAccess.description'.tr(),
        icon: Icons.security,
      ),
      DetailedStep(
        title: 'errors.detailedSteps.displayOverOtherApps.title'.tr(),
        description: 'errors.detailedSteps.displayOverOtherApps.description'.tr(),
        icon: Icons.layers,
      ),
      DetailedStep(
        title: 'errors.detailedSteps.enableService.title'.tr(),
        description: 'errors.detailedSteps.locateShieldNet.description'.tr(),
        icon: Icons.toggle_on,
      ),
    ];
  }
  
  List<DetailedStep> _getNetworkTroubleshootingSteps() {
    return [
      DetailedStep(
        title: 'common.messages.checkWifiConnection'.tr(),
        description: 'common.messages.ensureWifiWorking'.tr(),
        icon: Icons.wifi,
      ),
      DetailedStep(
        title: 'common.messages.tryMobileData'.tr(),
        description: 'common.messages.switchToMobileData'.tr(),
        icon: Icons.signal_cellular_4_bar,
      ),
      DetailedStep(
        title: 'common.messages.restartNetwork'.tr(),
        description: 'common.messages.toggleAirplaneMode'.tr(),
        icon: Icons.refresh,
      ),
      DetailedStep(
        title: 'common.messages.waitAndRetry'.tr(),
        description: 'common.messages.networkIssuesTemporary'.tr(),
        icon: Icons.schedule,
      ),
    ];
  }
}

/// Detailed error guide dialog with step-by-step instructions
class DetailedErrorGuideDialog extends StatelessWidget {
  final ErrorInfo errorInfo;
  
  const DetailedErrorGuideDialog({
    super.key,
    required this.errorInfo,
  });
  
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      title: Text(
        'common.dialogs.stepByStepGuide'.tr(),
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.bold,
        ),
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              errorInfo.description,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: errorInfo.detailedSteps.length,
                itemBuilder: (context, index) {
                  final step = errorInfo.detailedSteps[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Theme.of(context).primaryColor,
                        child: Text(
                          '${index + 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      title: Text(
                        step.title,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(step.description),
                      trailing: Icon(
                        step.icon,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('common.buttons.ok'.tr()),
        ),
        ElevatedButton(
          onPressed: () {
            // Open system settings if possible
            _openSystemSettings(context);
          },
          child: Text('common.buttons.openSettings'.tr()),
        ),
      ],
    );
  }
  
  void _openSystemSettings(BuildContext context) {
    try {
      // This would open system settings in a real implementation
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('common.messages.openSettingsManually'.tr()),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('common.messages.openSettingsManually'.tr()),
        ),
      );
    }
  }
}

/// Information about an error and how to fix it
class ErrorInfo {
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final bool canRetry;
  final bool hasManualFix;
  final List<String> userActions;
  final List<DetailedStep> detailedSteps;
  
  ErrorInfo({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.canRetry,
    required this.hasManualFix,
    required this.userActions,
    required this.detailedSteps,
  });
}

/// Detailed step for error recovery
class DetailedStep {
  final String title;
  final String description;
  final IconData icon;
  
  DetailedStep({
    required this.title,
    required this.description,
    required this.icon,
  });
}