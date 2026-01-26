import 'package:flutter/material.dart';

/// Shadow definitions for different elevation levels
/// Provides consistent depth and elevation throughout the app
class AppShadows {
  // ===== ELEVATION LEVEL 1 =====
  // For subtle elevation (small cards, chips)
  static final List<BoxShadow> shadow1 = [
    BoxShadow(
      color: Colors.black.withOpacity(0.04),
      blurRadius: 4,
      offset: const Offset(0, 2),
    ),
  ];

  // ===== ELEVATION LEVEL 2 =====
  // For medium elevation (buttons, cards)
  static final List<BoxShadow> shadow2 = [
    BoxShadow(
      color: Colors.black.withOpacity(0.06),
      blurRadius: 8,
      offset: const Offset(0, 4),
    ),
  ];

  // ===== ELEVATION LEVEL 3 =====
  // For high elevation (floating elements, dropdowns)
  static final List<BoxShadow> shadow3 = [
    BoxShadow(
      color: Colors.black.withOpacity(0.08),
      blurRadius: 16,
      offset: const Offset(0, 8),
    ),
  ];

  // ===== ELEVATION LEVEL 4 =====
  // For maximum elevation (modals, bottom sheets)
  static final List<BoxShadow> shadow4 = [
    BoxShadow(
      color: Colors.black.withOpacity(0.12),
      blurRadius: 24,
      offset: const Offset(0, 12),
    ),
  ];
}
