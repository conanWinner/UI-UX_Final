import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../widgets/language_aware_widget.dart';

/// Helper class for navigation with language-aware titles
class NavigationHelper {
  /// Create an AppBar that updates its title when language changes
  static PreferredSizeWidget createLanguageAwareAppBar({
    required String titleKey,
    List<Widget>? actions,
    Widget? leading,
    bool automaticallyImplyLeading = true,
    Color? backgroundColor,
    Color? foregroundColor,
    double? elevation,
  }) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(kToolbarHeight),
      child: LanguageAwareWidget(
        builder: (context, languageCode) {
          return AppBar(
            title: Text(titleKey.tr()),
            actions: actions,
            leading: leading,
            automaticallyImplyLeading: automaticallyImplyLeading,
            backgroundColor: backgroundColor,
            foregroundColor: foregroundColor,
            elevation: elevation,
          );
        },
      ),
    );
  }

  /// Create a language-aware page title widget
  static Widget createLanguageAwareTitle({
    required String titleKey,
    TextStyle? style,
    TextAlign? textAlign,
    int? maxLines,
    TextOverflow? overflow,
  }) {
    return LanguageAwareWidget(
      builder: (context, languageCode) {
        return Text(
          titleKey.tr(),
          style: style,
          textAlign: textAlign,
          maxLines: maxLines,
          overflow: overflow,
        );
      },
    );
  }

  /// Create a language-aware button with text that updates on language change
  static Widget createLanguageAwareButton({
    required String textKey,
    required VoidCallback? onPressed,
    ButtonStyle? style,
    Widget? icon,
  }) {
    return LanguageAwareWidget(
      builder: (context, languageCode) {
        final buttonText = Text(textKey.tr());
        
        if (icon != null) {
          return ElevatedButton.icon(
            onPressed: onPressed,
            icon: icon,
            label: buttonText,
            style: style,
          );
        } else {
          return ElevatedButton(
            onPressed: onPressed,
            style: style,
            child: buttonText,
          );
        }
      },
    );
  }

  /// Create a language-aware text widget
  static Widget createLanguageAwareText({
    required String textKey,
    Map<String, String>? namedArgs,
    TextStyle? style,
    TextAlign? textAlign,
    int? maxLines,
    TextOverflow? overflow,
  }) {
    return LanguageAwareWidget(
      builder: (context, languageCode) {
        return Text(
          namedArgs != null ? textKey.tr(namedArgs: namedArgs) : textKey.tr(),
          style: style,
          textAlign: textAlign,
          maxLines: maxLines,
          overflow: overflow,
        );
      },
    );
  }

  /// Show a language-aware snackbar
  static void showLanguageAwareSnackBar({
    required BuildContext context,
    required String messageKey,
    Map<String, String>? namedArgs,
    Duration? duration,
    SnackBarAction? action,
  }) {
    final message = namedArgs != null 
        ? messageKey.tr(namedArgs: namedArgs) 
        : messageKey.tr();
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: duration ?? const Duration(seconds: 4),
        action: action,
      ),
    );
  }

  /// Show a language-aware dialog
  static Future<T?> showLanguageAwareDialog<T>({
    required BuildContext context,
    required String titleKey,
    required String contentKey,
    Map<String, String>? titleArgs,
    Map<String, String>? contentArgs,
    List<Widget>? actions,
    bool barrierDismissible = true,
  }) {
    return showDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (context) => LanguageAwareWidget(
        builder: (context, languageCode) {
          return AlertDialog(
            title: Text(
              titleArgs != null 
                  ? titleKey.tr(namedArgs: titleArgs) 
                  : titleKey.tr(),
            ),
            content: Text(
              contentArgs != null 
                  ? contentKey.tr(namedArgs: contentArgs) 
                  : contentKey.tr(),
            ),
            actions: actions,
          );
        },
      ),
    );
  }
}