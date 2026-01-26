import 'package:flutter/material.dart';

/// Helper class to preserve widget state during language changes
class StatePreservationHelper {
  /// Preserve scroll position during language changes
  static Widget preserveScrollPosition({
    required Widget child,
    String? restorationId,
  }) {
    return RestorationScope(
      restorationId: restorationId ?? 'scroll_preservation',
      child: child,
    );
  }

  /// Preserve form state during language changes
  static Widget preserveFormState({
    required Widget child,
    String? restorationId,
  }) {
    return RestorationScope(
      restorationId: restorationId ?? 'form_preservation',
      child: child,
    );
  }

  /// Preserve tab controller state during language changes
  static Widget preserveTabState({
    required Widget child,
    String? restorationId,
  }) {
    return RestorationScope(
      restorationId: restorationId ?? 'tab_preservation',
      child: child,
    );
  }

  /// Preserve page view state during language changes
  static Widget preservePageViewState({
    required Widget child,
    String? restorationId,
  }) {
    return RestorationScope(
      restorationId: restorationId ?? 'pageview_preservation',
      child: child,
    );
  }
}

/// Mixin for preserving specific state values during language changes
mixin StatePreservationMixin<T extends StatefulWidget> on State<T> {
  final Map<String, dynamic> _preservedState = {};

  /// Preserve a value with a key
  void preserveValue(String key, dynamic value) {
    _preservedState[key] = value;
  }

  /// Retrieve a preserved value
  T? getPreservedValue<T>(String key) {
    return _preservedState[key] as T?;
  }

  /// Clear all preserved values
  void clearPreservedValues() {
    _preservedState.clear();
  }

  /// Check if a value is preserved
  bool hasPreservedValue(String key) {
    return _preservedState.containsKey(key);
  }

  @override
  void dispose() {
    clearPreservedValues();
    super.dispose();
  }
}

/// Widget that preserves its child's state during rebuilds
class StatePreservationWrapper extends StatefulWidget {
  final Widget child;
  final String? preservationId;

  const StatePreservationWrapper({
    super.key,
    required this.child,
    this.preservationId,
  });

  @override
  State<StatePreservationWrapper> createState() => _StatePreservationWrapperState();
}

class _StatePreservationWrapperState extends State<StatePreservationWrapper>
    with AutomaticKeepAliveClientMixin {
  
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}