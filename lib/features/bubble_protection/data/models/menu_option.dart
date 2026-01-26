import 'package:flutter/material.dart';

/// Enum representing different types of menu options
enum MenuOptionType {
  /// Settings option to configure bubble behavior
  settings,
  
  /// History option to view blocked links
  history,
  
  /// Clipboard option to check clipboard content
  clipboard,
  
  /// Toggle option to enable/disable protection
  toggle,
  
  /// Custom option for extensibility
  custom,
}

/// Data model representing a menu option in the bubble expansion menu
class MenuOption {
  /// Unique identifier for the menu option
  final String id;
  
  /// Display title for the menu option
  final String title;
  
  /// Icon to display for the menu option
  final IconData icon;
  
  /// Type of menu option for categorization
  final MenuOptionType type;
  
  /// Callback function when option is tapped
  final VoidCallback? onTap;
  
  /// Whether the option is currently enabled
  final bool isEnabled;
  
  /// Whether the option is currently selected/active
  final bool isSelected;
  
  /// Optional badge text to display on the option
  final String? badgeText;
  
  /// Color for the option icon and text
  final Color? color;
  
  /// Optional subtitle for additional information
  final String? subtitle;

  const MenuOption({
    required this.id,
    required this.title,
    required this.icon,
    required this.type,
    this.onTap,
    this.isEnabled = true,
    this.isSelected = false,
    this.badgeText,
    this.color,
    this.subtitle,
  });

  /// Create a copy of this menu option with updated values
  MenuOption copyWith({
    String? id,
    String? title,
    IconData? icon,
    MenuOptionType? type,
    VoidCallback? onTap,
    bool? isEnabled,
    bool? isSelected,
    String? badgeText,
    Color? color,
    String? subtitle,
  }) {
    return MenuOption(
      id: id ?? this.id,
      title: title ?? this.title,
      icon: icon ?? this.icon,
      type: type ?? this.type,
      onTap: onTap ?? this.onTap,
      isEnabled: isEnabled ?? this.isEnabled,
      isSelected: isSelected ?? this.isSelected,
      badgeText: badgeText ?? this.badgeText,
      color: color ?? this.color,
      subtitle: subtitle ?? this.subtitle,
    );
  }

  /// Factory constructor for settings menu option
  factory MenuOption.settings({
    required VoidCallback onTap,
    bool isEnabled = true,
    String? subtitle,
  }) {
    return MenuOption(
      id: 'settings',
      title: 'Cài đặt',
      icon: Icons.settings,
      type: MenuOptionType.settings,
      onTap: onTap,
      isEnabled: isEnabled,
      subtitle: subtitle,
    );
  }

  /// Factory constructor for history menu option
  factory MenuOption.history({
    required VoidCallback onTap,
    bool isEnabled = true,
    String? badgeText,
    String? subtitle,
  }) {
    return MenuOption(
      id: 'history',
      title: 'Lịch sử chặn',
      icon: Icons.history,
      type: MenuOptionType.history,
      onTap: onTap,
      isEnabled: isEnabled,
      badgeText: badgeText,
      subtitle: subtitle,
    );
  }

  /// Factory constructor for clipboard menu option
  factory MenuOption.clipboard({
    required VoidCallback onTap,
    bool isEnabled = true,
    String? subtitle,
  }) {
    return MenuOption(
      id: 'clipboard',
      title: 'Kiểm tra Clipboard',
      icon: Icons.content_paste,
      type: MenuOptionType.clipboard,
      onTap: onTap,
      isEnabled: isEnabled,
      subtitle: subtitle,
    );
  }

  /// Factory constructor for toggle menu option
  factory MenuOption.toggle({
    required VoidCallback onTap,
    required bool isSelected,
    bool isEnabled = true,
    String? subtitle,
  }) {
    return MenuOption(
      id: 'toggle',
      title: isSelected ? 'Tắt bảo vệ' : 'Bật bảo vệ',
      icon: isSelected ? Icons.shield_outlined : Icons.shield,
      type: MenuOptionType.toggle,
      onTap: onTap,
      isEnabled: isEnabled,
      isSelected: isSelected,
      color: isSelected ? Colors.green : Colors.grey,
      subtitle: subtitle,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MenuOption &&
           other.id == id &&
           other.title == title &&
           other.icon == icon &&
           other.type == type &&
           other.isEnabled == isEnabled &&
           other.isSelected == isSelected &&
           other.badgeText == badgeText &&
           other.color == color &&
           other.subtitle == subtitle;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      title,
      icon,
      type,
      isEnabled,
      isSelected,
      badgeText,
      color,
      subtitle,
    );
  }

  @override
  String toString() {
    return 'MenuOption('
           'id: $id, '
           'title: $title, '
           'type: $type, '
           'isEnabled: $isEnabled, '
           'isSelected: $isSelected'
           ')';
  }
}