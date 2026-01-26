# Design Document

## Overview

The multilingual support system for ShieldNet will provide seamless language switching between Vietnamese and English. The design leverages Flutter's built-in internationalization (i18n) capabilities with a custom localization service to manage translations and language preferences.

## Architecture

### Core Components

1. **LocalizationService**: Manages language preferences and translation loading
2. **AppLocalizations**: Flutter's localization delegate for accessing translations
3. **LanguageProvider**: State management for current language selection
4. **SettingsScreen**: UI for language selection and other app settings
5. **TranslationExtractor**: Development tool to identify and extract hardcoded strings

### Data Flow

```
User Action (Language Change) 
→ SettingsScreen 
→ LanguageProvider 
→ LocalizationService 
→ SharedPreferences (Persistence) 
→ App Rebuild with New Locale
```

## Components and Interfaces

### 1. LocalizationService

```dart
class LocalizationService {
  static const String _languageKey = 'selected_language';
  
  // Get saved language preference
  Future<Locale> getSavedLanguage();
  
  // Save language preference
  Future<void> saveLanguage(String languageCode);
  
  // Get system language if supported
  Locale getSystemLanguage();
  
  // Get supported locales
  List<Locale> getSupportedLocales();
}
```

### 2. LanguageProvider (State Management)

```dart
class LanguageProvider extends ChangeNotifier {
  Locale _currentLocale;
  
  Locale get currentLocale => _currentLocale;
  
  Future<void> changeLanguage(String languageCode);
  Future<void> loadSavedLanguage();
}
```

### 3. Enhanced AppLocalizations

```dart
class AppLocalizations {
  final Locale locale;
  
  static AppLocalizations of(BuildContext context);
  
  // Translation methods for each feature
  String translate(String key);
  String translateWithParams(String key, Map<String, dynamic> params);
}
```

### 4. SettingsScreen

```dart
class SettingsScreen extends StatelessWidget {
  // Language selection UI
  Widget _buildLanguageSelector();
  
  // Other settings options
  Widget _buildSettingsOptions();
}
```

## Data Models

### Translation File Structure

```json
{
  "appTitle": "ShieldNet",
  "common": {
    "buttons": {
      "save": "Save",
      "cancel": "Cancel",
      "continue": "Continue"
    },
    "messages": {
      "loading": "Loading...",
      "error": "An error occurred"
    }
  },
  "settings": {
    "title": "Settings",
    "language": {
      "title": "Language",
      "english": "English",
      "vietnamese": "Tiếng Việt",
      "changed": "Language changed successfully"
    }
  },
  "onboarding": {
    // Existing onboarding translations
  },
  "home": {
    // Existing home translations
  },
  "bubble": {
    // Existing bubble translations
  },
  "link_scanner": {
    // Existing link scanner translations
  }
}
```

### Language Preference Model

```dart
class LanguagePreference {
  final String code;
  final String name;
  final String nativeName;
  
  static const List<LanguagePreference> supportedLanguages = [
    LanguagePreference('en', 'English', 'English'),
    LanguagePreference('vi', 'Vietnamese', 'Tiếng Việt'),
  ];
}
```

## Error Handling

### Translation Key Validation

1. **Missing Key Handling**: Return key name with warning prefix if translation not found
2. **Fallback Strategy**: Use English translation if Vietnamese translation is missing
3. **Development Mode**: Show visual indicators for missing translations
4. **Runtime Validation**: Log missing translation keys for debugging

### Language Loading Errors

1. **File Loading Failure**: Fall back to embedded default translations
2. **JSON Parsing Error**: Use cached translations or defaults
3. **Preference Loading Error**: Default to system language or English

## Testing Strategy

### Unit Tests

1. **LocalizationService Tests**
   - Language preference saving/loading
   - Supported locale validation
   - System language detection

2. **Translation Loading Tests**
   - JSON file parsing
   - Key existence validation
   - Parameter substitution

### Integration Tests

1. **Language Switching Flow**
   - Settings screen navigation
   - Language selection interaction
   - UI update verification

2. **Persistence Tests**
   - Language preference storage
   - App restart language retention

### Widget Tests

1. **SettingsScreen Tests**
   - Language selector rendering
   - Selection state management
   - Navigation behavior

2. **Translation Display Tests**
   - Text rendering in different languages
   - Parameter substitution in UI
   - Fallback behavior verification

## Implementation Phases

### Phase 1: Core Infrastructure
- Set up Flutter localization
- Create LocalizationService
- Implement LanguageProvider
- Basic translation loading

### Phase 2: Translation Consolidation
- Extract hardcoded strings from all screens
- Organize translation keys hierarchically
- Complete Vietnamese translations
- Update existing translation files

### Phase 3: Settings Integration
- Create SettingsScreen
- Add language selector UI
- Implement settings navigation from home page
- Add language change persistence

### Phase 4: UI Integration
- Apply translations to all screens
- Update all hardcoded text references
- Implement immediate language switching
- Add loading states and error handling

### Phase 5: Testing & Polish
- Comprehensive testing suite
- Performance optimization
- Edge case handling
- User experience refinements

## Performance Considerations

1. **Translation Caching**: Cache loaded translations in memory
2. **Lazy Loading**: Load translations only when needed
3. **Minimal Rebuilds**: Use efficient state management to minimize widget rebuilds
4. **Asset Optimization**: Optimize translation file sizes

## Security Considerations

1. **Input Validation**: Validate language codes before processing
2. **File Access**: Secure access to translation files
3. **Preference Storage**: Encrypt sensitive preference data if needed

## Accessibility

1. **Screen Reader Support**: Ensure translations work with accessibility services
2. **Text Scaling**: Support dynamic text sizing in both languages
3. **RTL Support**: Prepare architecture for future RTL language support