import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../widgets/language_aware_widget.dart';

/// Helper class for smooth language transition animations
class LanguageTransitionHelper {
  /// Create an animated widget that smoothly transitions when language changes
  static Widget createAnimatedLanguageTransition({
    required Widget Function(BuildContext context, String languageCode) builder,
    Duration duration = const Duration(milliseconds: 300),
    Curve curve = Curves.easeInOut,
  }) {
    return LanguageAwareWidget(
      builder: (context, languageCode) {
        return AnimatedSwitcher(
          duration: duration,
          switchInCurve: curve,
          switchOutCurve: curve,
          child: Container(
            key: ValueKey(languageCode),
            child: builder(context, languageCode),
          ),
        );
      },
    );
  }

  /// Create a fade transition for language changes
  static Widget createFadeTransition({
    required Widget Function(BuildContext context, String languageCode) builder,
    Duration duration = const Duration(milliseconds: 250),
  }) {
    return createAnimatedLanguageTransition(
      builder: builder,
      duration: duration,
      curve: Curves.easeInOut,
    );
  }

  /// Create a slide transition for language changes
  static Widget createSlideTransition({
    required Widget Function(BuildContext context, String languageCode) builder,
    Duration duration = const Duration(milliseconds: 300),
    Offset beginOffset = const Offset(1.0, 0.0),
  }) {
    return LanguageAwareWidget(
      builder: (context, languageCode) {
        return AnimatedSwitcher(
          duration: duration,
          transitionBuilder: (Widget child, Animation<double> animation) {
            return SlideTransition(
              position: Tween<Offset>(
                begin: beginOffset,
                end: Offset.zero,
              ).animate(CurvedAnimation(
                parent: animation,
                curve: Curves.easeInOut,
              )),
              child: child,
            );
          },
          child: Container(
            key: ValueKey(languageCode),
            child: builder(context, languageCode),
          ),
        );
      },
    );
  }

  /// Create a scale transition for language changes
  static Widget createScaleTransition({
    required Widget Function(BuildContext context, String languageCode) builder,
    Duration duration = const Duration(milliseconds: 200),
  }) {
    return LanguageAwareWidget(
      builder: (context, languageCode) {
        return AnimatedSwitcher(
          duration: duration,
          transitionBuilder: (Widget child, Animation<double> animation) {
            return ScaleTransition(
              scale: animation,
              child: child,
            );
          },
          child: Container(
            key: ValueKey(languageCode),
            child: builder(context, languageCode),
          ),
        );
      },
    );
  }

  /// Create a custom transition for language changes
  static Widget createCustomTransition({
    required Widget Function(BuildContext context, String languageCode) builder,
    required Widget Function(Widget child, Animation<double> animation) transitionBuilder,
    Duration duration = const Duration(milliseconds: 300),
  }) {
    return LanguageAwareWidget(
      builder: (context, languageCode) {
        return AnimatedSwitcher(
          duration: duration,
          transitionBuilder: transitionBuilder,
          child: Container(
            key: ValueKey(languageCode),
            child: builder(context, languageCode),
          ),
        );
      },
    );
  }
}

/// Widget that provides a loading overlay during language transitions
class LanguageTransitionOverlay extends StatelessWidget {
  final Widget child;
  final String? loadingMessageKey;

  const LanguageTransitionOverlay({
    super.key,
    required this.child,
    this.loadingMessageKey,
  });

  @override
  Widget build(BuildContext context) {
    return LanguageAwareWidget(
      builder: (context, languageCode) {
        return Stack(
          children: [
            child,
            if (context.isLanguageLoading)
              Container(
                color: Colors.black.withOpacity(0.3),
                child: Center(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CircularProgressIndicator(),
                          const SizedBox(height: 16),
                          Text(
                            loadingMessageKey?.tr() ?? 'settings.language.loading'.tr(),
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}