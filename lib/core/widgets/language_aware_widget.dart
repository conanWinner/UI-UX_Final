import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';

/// A widget that rebuilds when language changes
/// Use this to wrap widgets that need to update immediately when language changes
class LanguageAwareWidget extends StatelessWidget {
  final Widget Function(BuildContext context, String languageCode) builder;
  
  const LanguageAwareWidget({
    super.key,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageProvider>(
      builder: (context, languageProvider, child) {
        return builder(context, languageProvider.currentLanguageCode);
      },
    );
  }
}

/// A mixin that can be used with StatefulWidget to maintain state during language changes
mixin LanguageAwareStateMixin<T extends StatefulWidget> on State<T> {
  late String _currentLanguage;
  
  @override
  void initState() {
    super.initState();
    _currentLanguage = context.read<LanguageProvider>().currentLanguageCode;
  }
  
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final newLanguage = context.read<LanguageProvider>().currentLanguageCode;
    if (_currentLanguage != newLanguage) {
      _currentLanguage = newLanguage;
      onLanguageChanged(newLanguage);
    }
  }
  
  /// Override this method to handle language changes
  /// This is called when the language changes while the widget is active
  void onLanguageChanged(String newLanguageCode) {
    // Default implementation does nothing
    // Override in your widget to handle language changes
  }
}

/// Extension to easily access language provider from context
extension LanguageContext on BuildContext {
  LanguageProvider get languageProvider => read<LanguageProvider>();
  LanguageProvider get watchLanguageProvider => watch<LanguageProvider>();
  
  /// Get current language code
  String get currentLanguageCode => read<LanguageProvider>().currentLanguageCode;
  
  /// Check if language is currently changing
  bool get isLanguageLoading => watch<LanguageProvider>().isLoading;
}