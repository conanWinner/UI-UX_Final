# Implementation Plan

- [x] 1. Set up core localization infrastructure
  - Create LocalizationService class with language preference management
  - Set up Flutter localization delegates and supported locales in main.dart
  - Create LanguageProvider for state management using ChangeNotifier
  - Configure app to use localization delegates
  - _Requirements: 1.3, 1.5_

- [x] 2. Consolidate and organize translation files
  - [x] 2.1 Extract hardcoded strings from all Dart files
    - Scan through all presentation layer files to identify hardcoded text
    - Create comprehensive list of all text strings used in the app
    - Organize strings by feature and screen hierarchy
    - _Requirements: 2.1, 2.2_

  - [x] 2.2 Reorganize existing translation files
    - Merge and restructure existing en.json and vi.json files
    - Add missing translations for all identified hardcoded strings
    - Create hierarchical key structure matching app organization
    - Add common/shared translations section
    - _Requirements: 2.2, 2.3_

  - [x] 2.3 Add settings and language-specific translations
    - Add settings screen translations for both languages
    - Add language selection UI text
    - Add success/error messages for language switching
    - _Requirements: 2.3, 5.4_

- [x] 3. Create settings screen and language selector
  - [x] 3.1 Create SettingsScreen widget
    - Design settings screen layout with language selection
    - Implement language selector with radio buttons or dropdown
    - Add visual indicators for currently selected language
    - Create navigation back to home screen
    - _Requirements: 5.1, 5.2, 5.3, 5.5_

  - [x] 3.2 Integrate settings access from home page
    - Add settings navigation to the gear icon on home page
    - Implement proper routing to settings screen
    - Ensure settings screen uses current language for display
    - _Requirements: 5.1_

- [x] 4. Implement language switching functionality
  - [x] 4.1 Create language change logic
    - Implement immediate language switching in LanguageProvider
    - Add language preference persistence using SharedPreferences
    - Create language loading from saved preferences on app start
    - Handle system language detection and fallback logic
    - _Requirements: 1.1, 1.2, 1.3, 1.5_

  - [x] 4.2 Implement real-time UI updates
    - Ensure all widgets rebuild when language changes
    - Update navigation titles and button labels immediately
    - Maintain current screen state during language switching
    - Add loading states during language transitions
    - _Requirements: 4.1, 4.2, 4.3, 4.4, 4.5_

- [x] 5. Update all screens to use translations
  - [x] 5.1 Update onboarding screens
    - Replace all hardcoded strings in onboarding flow with translation calls
    - Update welcome, security, features, permissions, and ready screens
    - Ensure step indicators and navigation work with translations
    - _Requirements: 3.1_

  - [x] 5.2 Update home page components
    - Replace hardcoded strings in home page with translation calls
    - Update quick check section, advanced section, and status indicators
    - Update bottom sheets and dialog content
    - _Requirements: 3.2_

  - [x] 5.3 Update bubble protection screens
    - Replace hardcoded strings in bubble setup, control, and settings screens
    - Update bubble widget text and menu options
    - Update permission request dialogs and status messages
    - _Requirements: 3.3_

  - [x] 5.4 Update link scanner screens
    - Replace hardcoded strings in link scanner settings and history screens
    - Update warning dialogs and safety badges
    - Update statistics and status displays
    - _Requirements: 3.4_

  - [x] 5.5 Update app protection screens
    - Replace hardcoded strings in app selection screen
    - Update search functionality and app categorization labels
    - _Requirements: 3.5_

  - [x] 5.6 Update common components and dialogs
    - Replace hardcoded strings in error dialogs, loading states, and snackbars
    - Update button labels, form validation messages, and tooltips
    - Update navigation drawer and bottom navigation if present
    - _Requirements: 3.6_

- [x] 6. Add error handling and validation
  - [x] 6.1 Implement translation key validation
    - Add development mode indicators for missing translation keys
    - Implement fallback strategy for missing translations
    - Add runtime logging for translation errors
    - _Requirements: 2.5_

  - [x] 6.2 Handle language loading errors
    - Add error handling for translation file loading failures
    - Implement graceful degradation when translations are unavailable
    - Add retry mechanisms for failed language switches
    - _Requirements: 1.2, 4.1_

- [x] 7. Testing and quality assurance
  - [x] 7.1 Write unit tests for localization service
    - Test language preference saving and loading
    - Test supported locale validation
    - Test system language detection
    - _Requirements: 1.3, 1.5_

  - [x] 7.2 Write integration tests for language switching
    - Test complete language switching flow from settings
    - Test UI updates after language change
    - Test persistence across app restarts
    - _Requirements: 1.1, 1.2, 4.1, 4.2_

  - [x] 7.3 Write widget tests for settings screen
    - Test settings screen rendering and navigation
    - Test language selector interaction
    - Test visual indicators for selected language
    - _Requirements: 5.1, 5.2, 5.3_

- [x] 8. Performance optimization and final integration
  - [x] 8.1 Optimize translation loading and caching
    - Implement efficient translation caching strategy
    - Optimize memory usage for translation data
    - Add performance monitoring for language switches
    - _Requirements: 4.1_

  - [x] 8.2 Final integration and testing
    - Test complete app flow in both languages
    - Verify all screens display correctly in Vietnamese and English
    - Test edge cases and error scenarios
    - Perform user acceptance testing for language switching experience
    - _Requirements: 1.1, 1.2, 3.1, 3.2, 3.3, 3.4, 3.5, 3.6_