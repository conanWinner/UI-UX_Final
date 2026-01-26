import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/engines/animation_engine.dart';
import '../../data/models/menu_configuration.dart';
import '../../data/models/menu_option.dart';

/// Expandable menu widget with sophisticated animations and interactions
class ExpandableMenuWidget extends StatefulWidget {
  /// Menu configuration defining options and behavior
  final MenuConfiguration configuration;
  
  /// Animation engine for menu animations
  final AnimationEngine animationEngine;
  
  /// Position of the bubble (center point for menu expansion)
  final Offset bubblePosition;
  
  /// Screen size for boundary calculations
  final Size screenSize;
  
  /// Whether the menu is currently expanded
  final bool isExpanded;
  
  /// Callback when menu item is tapped
  final ValueChanged<MenuOption>? onMenuItemTap;
  
  /// Callback when menu should collapse (outside tap)
  final VoidCallback? onCollapseRequested;
  
  /// Callback when menu expansion state changes
  final ValueChanged<bool>? onExpansionChanged;

  const ExpandableMenuWidget({
    super.key,
    required this.configuration,
    required this.animationEngine,
    required this.bubblePosition,
    required this.screenSize,
    required this.isExpanded,
    this.onMenuItemTap,
    this.onCollapseRequested,
    this.onExpansionChanged,
  });

  @override
  State<ExpandableMenuWidget> createState() => _ExpandableMenuWidgetState();
}

class _ExpandableMenuWidgetState extends State<ExpandableMenuWidget> {
  /// List of calculated menu item positions
  List<Offset> _menuItemPositions = [];
  
  /// Whether menu is currently animating
  bool _isAnimating = false;

  @override
  void initState() {
    super.initState();
    _calculateMenuItemPositions();
    
    // Listen to animation updates
    widget.animationEngine.addMenuListener(_onAnimationUpdate);
    widget.animationEngine.addMenuBackgroundListener(_onAnimationUpdate);
  }

  @override
  void dispose() {
    // Remove animation listeners
    widget.animationEngine.removeMenuListener(_onAnimationUpdate);
    widget.animationEngine.removeMenuBackgroundListener(_onAnimationUpdate);
    
    super.dispose();
  }

  @override
  void didUpdateWidget(ExpandableMenuWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    // Recalculate positions if configuration or bubble position changed
    if (oldWidget.configuration != widget.configuration ||
        oldWidget.bubblePosition != widget.bubblePosition ||
        oldWidget.screenSize != widget.screenSize) {
      _calculateMenuItemPositions();
    }
    
    // Handle expansion state changes
    if (oldWidget.isExpanded != widget.isExpanded) {
      _handleExpansionChange();
    }
  }

  /// Calculate menu item positions based on configuration
  void _calculateMenuItemPositions() {
    _menuItemPositions = widget.configuration.calculateItemPositions(
      widget.bubblePosition,
      widget.screenSize,
    );
  }

  /// Handle menu expansion state changes
  void _handleExpansionChange() {
    if (widget.isExpanded) {
      _expandMenu();
    } else {
      _collapseMenu();
    }
  }

  /// Expand the menu with animation
  Future<void> _expandMenu() async {
    if (_isAnimating) return;
    
    setState(() {
      _isAnimating = true;
    });
    
    try {
      await widget.animationEngine.expandMenu(widget.configuration);
      widget.onExpansionChanged?.call(true);
    } finally {
      if (mounted) {
        setState(() {
          _isAnimating = false;
        });
      }
    }
  }

  /// Collapse the menu with animation
  Future<void> _collapseMenu() async {
    if (_isAnimating) return;
    
    setState(() {
      _isAnimating = true;
    });
    
    try {
      await widget.animationEngine.collapseMenu();
      widget.onExpansionChanged?.call(false);
    } finally {
      if (mounted) {
        setState(() {
          _isAnimating = false;
        });
      }
    }
  }

  /// Handle animation updates
  void _onAnimationUpdate() {
    if (mounted) {
      setState(() {
        // Trigger rebuild for animation frames
      });
    }
  }

  /// Handle menu item tap
  void _handleMenuItemTap(MenuOption option) {
    if (!option.isEnabled) return;
    
    // Provide haptic feedback if enabled
    if (widget.configuration.enableHapticFeedback) {
      HapticFeedback.lightImpact();
    }
    
    // Call the option's callback
    option.onTap?.call();
    
    // Notify parent widget
    widget.onMenuItemTap?.call(option);
    
    // Auto-collapse menu after selection
    widget.onCollapseRequested?.call();
  }

  /// Handle outside tap to collapse menu
  void _handleOutsideTap() {
    if (widget.configuration.autoCollapseOnOutsideTap) {
      widget.onCollapseRequested?.call();
    }
  }

  /// Build menu background overlay
  Widget _buildMenuBackground() {
    if (!widget.configuration.showBackground || !widget.isExpanded) {
      return const SizedBox.shrink();
    }
    
    final opacity = widget.animationEngine.menuBackgroundOpacity * 
                   widget.configuration.backgroundOpacity;
    
    return Positioned.fill(
      child: GestureDetector(
        onTap: _handleOutsideTap,
        child: Container(
          color: widget.configuration.backgroundColor.withValues(alpha: opacity),
        ),
      ),
    );
  }

  /// Build individual menu item
  Widget _buildMenuItem(MenuOption option, int index) {
    if (index >= _menuItemPositions.length) {
      return const SizedBox.shrink();
    }
    
    final position = _menuItemPositions[index];
    final itemValues = widget.animationEngine.menuItemValues;
    final animationValue = index < itemValues.length ? itemValues[index] : 0.0;
    
    // Calculate item appearance based on animation style
    Widget itemWidget = _buildMenuItemContent(option, animationValue);
    
    // Apply animation transformations
    itemWidget = _applyAnimationTransforms(itemWidget, animationValue, index);
    
    return Positioned(
      left: position.dx - widget.configuration.itemSize / 2,
      top: position.dy - widget.configuration.itemSize / 2,
      child: itemWidget,
    );
  }

  /// Build menu item content
  Widget _buildMenuItemContent(MenuOption option, double animationValue) {
    final isEnabled = option.isEnabled && animationValue > 0.1;
    final itemColor = option.color ?? (isEnabled ? Colors.blue : Colors.grey);
    
    return GestureDetector(
      onTap: isEnabled ? () => _handleMenuItemTap(option) : null,
      child: Container(
        width: widget.configuration.itemSize,
        height: widget.configuration.itemSize,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          borderRadius: BorderRadius.circular(widget.configuration.itemBorderRadius),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2 * animationValue),
              blurRadius: 4,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Stack(
          children: [
            // Main icon
            Center(
              child: Icon(
                option.icon,
                color: itemColor.withValues(alpha: isEnabled ? 1.0 : 0.5),
                size: widget.configuration.itemSize * 0.4,
              ),
            ),
            
            // Badge if present
            if (option.badgeText != null)
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 16,
                    minHeight: 16,
                  ),
                  child: Text(
                    option.badgeText!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            
            // Selection indicator
            if (option.isSelected)
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1),
                  ),
                  child: const Icon(
                    Icons.check,
                    color: Colors.white,
                    size: 8,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Apply animation transforms based on animation style
  Widget _applyAnimationTransforms(Widget child, double animationValue, int index) {
    switch (widget.configuration.animationStyle) {
      case MenuAnimationStyle.fade:
        return Opacity(
          opacity: animationValue,
          child: child,
        );
        
      case MenuAnimationStyle.scale:
        return Transform.scale(
          scale: animationValue,
          child: child,
        );
        
      case MenuAnimationStyle.slide:
        final slideOffset = Offset(
          (1 - animationValue) * 20,
          (1 - animationValue) * 20,
        );
        return Transform.translate(
          offset: slideOffset,
          child: Opacity(
            opacity: animationValue,
            child: child,
          ),
        );
        
      case MenuAnimationStyle.staggered:
        return Transform.scale(
          scale: animationValue,
          child: Opacity(
            opacity: animationValue,
            child: child,
          ),
        );
        
      case MenuAnimationStyle.spring:
        final bounceScale = animationValue + (math.sin(animationValue * math.pi * 2) * 0.1);
        return Transform.scale(
          scale: bounceScale.clamp(0.0, 1.2),
          child: child,
        );
    }
  }

  /// Build menu item label
  Widget _buildMenuItemLabel(MenuOption option, int index) {
    if (!widget.configuration.showLabels || index >= _menuItemPositions.length) {
      return const SizedBox.shrink();
    }
    
    final position = _menuItemPositions[index];
    final itemValues = widget.animationEngine.menuItemValues;
    final animationValue = index < itemValues.length ? itemValues[index] : 0.0;
    
    if (animationValue < 0.5) {
      return const SizedBox.shrink();
    }
    
    return Positioned(
      left: position.dx - 50,
      top: position.dy + widget.configuration.itemSize / 2 + 8,
      child: Opacity(
        opacity: (animationValue - 0.5) * 2,
        child: Container(
          width: 100,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            option.title,
            style: widget.configuration.labelTextStyle ?? 
                   const TextStyle(
                     color: Colors.white,
                     fontSize: 12,
                     fontWeight: FontWeight.w500,
                   ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isExpanded && widget.animationEngine.menuExpansion == 0) {
      return const SizedBox.shrink();
    }
    
    return Stack(
      children: [
        // Background overlay
        _buildMenuBackground(),
        
        // Menu items
        ...widget.configuration.options.asMap().entries.map((entry) {
          final index = entry.key;
          final option = entry.value;
          return _buildMenuItem(option, index);
        }),
        
        // Menu item labels
        ...widget.configuration.options.asMap().entries.map((entry) {
          final index = entry.key;
          final option = entry.value;
          return _buildMenuItemLabel(option, index);
        }),
      ],
    );
  }
}