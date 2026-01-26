import 'package:flutter/material.dart';
import '../../data/models/scanned_link.dart';
import '../../../../app/theme/color_schemes.dart';

/// Badge widget to display link safety status
class LinkSafetyBadge extends StatelessWidget {
  final SafetyStatus status;
  final VoidCallback? onTap;

  const LinkSafetyBadge({
    super.key,
    required this.status,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: _getBackgroundColor(),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _getBorderColor(),
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _getIcon(),
              size: 16,
              color: _getTextColor(),
            ),
            const SizedBox(width: 6),
            Text(
              _getLabel(),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: _getTextColor(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getBackgroundColor() {
    switch (status) {
      case SafetyStatus.safe:
        return AppColors.success10;
      case SafetyStatus.warning:
        return AppColors.warning10;
      case SafetyStatus.dangerous:
        return AppColors.error10;
      case SafetyStatus.unknown:
        return Colors.grey[100]!;
      case SafetyStatus.scanning:
        return Colors.blue[50]!;
    }
  }

  Color _getBorderColor() {
    switch (status) {
      case SafetyStatus.safe:
        return AppColors.success;
      case SafetyStatus.warning:
        return AppColors.warning;
      case SafetyStatus.dangerous:
        return AppColors.error;
      case SafetyStatus.unknown:
        return Colors.grey[400]!;
      case SafetyStatus.scanning:
        return Colors.blue[400]!;
    }
  }

  Color _getTextColor() {
    switch (status) {
      case SafetyStatus.safe:
        return AppColors.success;
      case SafetyStatus.warning:
        return AppColors.warning;
      case SafetyStatus.dangerous:
        return AppColors.error;
      case SafetyStatus.unknown:
        return Colors.grey[700]!;
      case SafetyStatus.scanning:
        return Colors.blue[700]!;
    }
  }

  IconData _getIcon() {
    switch (status) {
      case SafetyStatus.safe:
        return Icons.check_circle;
      case SafetyStatus.warning:
        return Icons.warning_amber_rounded;
      case SafetyStatus.dangerous:
        return Icons.dangerous;
      case SafetyStatus.unknown:
        return Icons.help_outline;
      case SafetyStatus.scanning:
        return Icons.refresh;
    }
  }

  String _getLabel() {
    switch (status) {
      case SafetyStatus.safe:
        return 'SAFE';
      case SafetyStatus.warning:
        return 'WARNING';
      case SafetyStatus.dangerous:
        return 'NOT SAFE';
      case SafetyStatus.unknown:
        return 'UNKNOWN';
      case SafetyStatus.scanning:
        return 'SCANNING';
    }
  }
}
