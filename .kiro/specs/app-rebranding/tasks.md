# Implementation Plan - ShieldNet App Redesign

## Task List

- [x] 1. Setup Design System Foundation
  - Create new design system files with color palette, typography, spacing, and shadows
  - _Requirements: 1.1, 1.2, 1.3, 1.4, 1.5, 1.6, 1.7_

- [x] 1.1 Create color palette with teal #00BFA5
  - Update `lib/app/theme/color_schemes.dart` with new primary colors (primary, primary10-95)
  - Generate teal color shades from base #00BFA5
  - Keep existing semantic colors (success, danger, warning, info)
  - Update gradient definitions to use new primary colors
  - _Requirements: 1.1, 1.2, 1.6_

- [x] 1.2 Create typography system
  - Create `lib/app/theme/typography.dart` with text style definitions
  - Define display styles (display1, display2)
  - Define heading styles (h1, h2, h3, h4)
  - Define body styles (bodyLarge, bodyMedium, bodySmall)
  - Define label styles (labelLarge, labelMedium, labelSmall)
  - _Requirements: 1.3, 7.1, 7.2, 7.3_

- [x] 1.3 Create spacing and layout constants
  - Create `lib/app/theme/spacing.dart` with 8px grid spacing values
  - Define border radius constants (radiusSmall, radiusMedium, radiusLarge, etc.)
  - _Requirements: 1.4, 1.5_

- [x] 1.4 Create shadow definitions
  - Create `lib/app/theme/shadows.dart` with elevation levels (shadow1-4)
  - Define BoxShadow configurations for different elevations
  - _Requirements: 1.4_

- [x] 1.5 Update AppTheme to use new design system
  - Update `lib/app/theme/app_theme.dart` to use seedColor #00BFA5
  - Configure ThemeData with new color scheme
  - Set default text theme using typography system
  - _Requirements: 1.1, 1.7, 4.1, 4.2_

- [x] 2. Update Branding (ShieldNet → ShieldNet)
  - Replace all occurrences of "ShieldNet" with "ShieldNet" in translation files and UI
  - _Requirements: 2.1, 2.2, 2.4, 2.5_

- [x] 2.1 Update English translation file
  - Update `assets/translations/en.json`
  - Replace "ShieldNet" with "ShieldNet" in appTitle
  - Update all onboarding text references
  - Update home screen text references
  - Update bubble setup text references
  - _Requirements: 2.1, 2.2_

- [x] 2.2 Update Vietnamese translation file
  - Update `assets/translations/vi.json`
  - Replace "ShieldNet" with "ShieldNet" in appTitle
  - Update all onboarding text references (Vietnamese)
  - Update home screen text references (Vietnamese)
  - Update bubble setup text references (Vietnamese)
  - _Requirements: 2.1, 2.2_

- [x] 2.3 Update metadata and manifest files
  - Update `README.md` with ShieldNet branding
  - Update `pubspec.yaml` description
  - Update `web/manifest.json` name and short_name
  - Update `web/index.html` title and meta tags
  - _Requirements: 2.4, 2.5_

- [x] 3. Redesign Splash Screen
  - Implement new minimal splash screen with gradient background and ShieldNet branding
  - _Requirements: 3.1, 3.2, 3.3, 3.4, 3.5, 3.6_

- [x] 3.1 Update splash screen UI
  - Update `lib/app/presentation/pages/splash_screen.dart`
  - Change background to gradient (primary60 to primary90)
  - Update logo container with gradient background (primary10 to primary20)
  - Update app name to "ShieldNet" using display2 style
  - Remove subtitle text
  - Update loading indicator color to white
  - _Requirements: 3.1, 3.2, 3.6_

- [x] 3.2 Add splash screen animations
  - Add fade-in animation for logo (300ms)
  - Add subtle scale animation for logo (0.9 to 1.0)
  - Reduce navigation delay to 300ms (from 500ms)
  - _Requirements: 3.3, 3.4, 3.5, 8.1, 8.2_

- [x] 4. Create Reusable UI Components
  - Build new button, card, and other UI components following design system
  - _Requirements: 6.1, 6.2, 6.3, 6.4, 6.5, 6.6_

- [x] 4.1 Create button components
  - Create `lib/core/widgets/buttons/primary_button.dart`
  - Implement primary button with gradient background and shadow
  - Add press animation (scale 0.96)
  - Create `lib/core/widgets/buttons/secondary_button.dart`
  - Implement secondary button with border and transparent background
  - Create `lib/core/widgets/buttons/text_button.dart` wrapper
  - _Requirements: 6.1, 6.2, 8.1_

- [x] 4.2 Create card components
  - Create `lib/core/widgets/cards/feature_card.dart`
  - Implement feature card with icon container, title, description
  - Add tap animation (scale 0.98)
  - Add ripple effect
  - Use design system spacing, radius, and shadows
  - _Requirements: 6.3, 8.1_

- [x] 4.3 Create bottom sheet component
  - Create `lib/core/widgets/bottom_sheets/app_bottom_sheet.dart`
  - Implement bottom sheet with rounded top corners (radiusXLarge)
  - Add handle indicator at top
  - Use shadow4 for elevation
  - _Requirements: 6.5_

- [x] 4.4 Create dialog component
  - Create `lib/core/widgets/dialogs/app_dialog.dart`
  - Implement dialog with backdrop blur effect
  - Use radiusXXLarge for corners
  - Use shadow4 for elevation
  - _Requirements: 6.6_

- [-] 5. Redesign Home Screen
  - Update home screen with new card-based layout and design system
  - _Requirements: 4.1, 4.2, 4.3, 4.4, 4.5, 4.6_

- [x] 5.1 Update home screen header
  - Update `lib/features/home/presentation/home_page.dart`
  - Change app title from "ShieldNet" to "ShieldNet"
  - Use h2 typography style with weight 700
  - Update header background to white with elevation 0
  - _Requirements: 2.2, 4.1_

- [x] 5.2 Update home screen greeting section
  - Update greeting text to use display2 style
  - Update subtitle to use bodyLarge style with neutral60 color
  - Apply proper spacing (spacing24, spacing8)
  - _Requirements: 4.1, 7.1, 7.2_

- [x] 5.3 Update quick check cards
  - Update `lib/features/home/presentation/widgets/cards/quick_check_card.dart`
  - Apply new feature card design (icon container, title, description)
  - Use primary10 background for icon containers
  - Use primary70 color for icons
  - Add tap animation and ripple effect
  - Apply spacing16 padding and radiusLarge
  - _Requirements: 4.2, 4.3, 4.6, 6.3, 8.1_

- [x] 5.4 Update bubble control card
  - Update `lib/features/home/presentation/widgets/cards/bubble_control_card.dart`
  - Apply new card design with status badge
  - Add "Active" or "Setup" badge with appropriate colors
  - Use feature card layout
  - _Requirements: 4.2, 4.3, 6.3_

- [x] 5.5 Update section headers
  - Update `lib/features/home/presentation/widgets/section_header.dart`
  - Use h3 typography style
  - Apply spacing16 margin bottom
  - Use neutral90 color
  - _Requirements: 4.3, 7.3_

- [x] 6. Redesign Onboarding Flow
  - Update all 4 onboarding screens with new design
  - _Requirements: 5.1, 5.2, 5.3, 5.4, 5.5, 5.6_

- [x] 6.1 Update onboarding progress indicator
  - Update `lib/features/onboarding/presentation/widgets/step_indicator.dart`
  - Use dots with size 8, spacing 8
  - Active dot color: primary60
  - Inactive dot color: neutral40
  - Add animated transitions between steps
  - _Requirements: 5.2, 8.3_

- [x] 6.2 Update welcome screen (Step 1)
  - Update `lib/features/onboarding/presentation/screens/welcome_screen.dart`
  - Update hero icon to 90x90 with gradient background
  - Update title to use display1 style
  - Update subtitle to use bodyLarge style
  - Update feature cards to use new card design
  - Update button to use primary button component
  - Add page enter animations for icon and cards
  - _Requirements: 5.1, 5.3, 5.4, 5.5, 5.6, 8.3_

- [x] 6.3 Update security screen (Step 2)
  - Update `lib/features/onboarding/presentation/screens/security_screen.dart`
  - Update hero icon (lock icon)
  - Update title and subtitle styles
  - Update feature cards layout
  - Update button component
  - Add page enter animations
  - _Requirements: 5.1, 5.3, 5.4, 5.5, 5.6_

- [x] 6.4 Update features screen (Step 3)
  - Update `lib/features/onboarding/presentation/screens/features_screen.dart`
  - Update hero icon
  - Update title and subtitle styles
  - Update feature cards (QR, Link, Message, App Protection)
  - Update button component
  - Add page enter animations
  - _Requirements: 5.1, 5.3, 5.4, 5.5, 5.6_

- [x] 6.5 Update ready screen (Step 4)
  - Update `lib/features/onboarding/presentation/screens/ready_screen.dart`
  - Update hero icon (check icon)
  - Update title and subtitle styles
  - Update feature list layout
  - Update privacy note styling
  - Update "Get Started" button to use primary button
  - Add page enter animations
  - _Requirements: 5.1, 5.3, 5.4, 5.5, 5.6_

- [x] 6.6 Update onboarding page transitions
  - Update `lib/features/onboarding/presentation/pages/onboarding_screen.dart`
  - Implement slide + fade transition (300ms)
  - Use easeInOut curve
  - Add skip button (text button, top right)
  - _Requirements: 5.4, 8.2, 8.3_

- [x] 7. Update Bubble Setup Screens
  - Apply new design to bubble setup flow screens
  - _Requirements: 4.1, 4.2, 4.3, 6.3_

- [x] 7.1 Update bubble setup intro screen
  - Update `lib/features/bubble_protection/presentation/screens/bubble_setup_intro_screen.dart`
  - Apply new typography styles
  - Update privacy points cards
  - Update continue button to use primary button
  - _Requirements: 5.1, 5.3, 6.1_

- [x] 7.2 Update bubble setup permission screen
  - Update `lib/features/bubble_protection/presentation/screens/bubble_setup_permission_screen.dart`
  - Update permission step cards
  - Update grant button to use primary button
  - Update skip button to use text button
  - _Requirements: 5.1, 5.3, 6.1, 6.2_

- [x] 7.3 Update bubble control screen
  - Update `lib/features/bubble_protection/presentation/screens/bubble_control_screen.dart`
  - Update status display with new badge design
  - Update how it works cards
  - Update start/stop buttons
  - _Requirements: 4.2, 6.1, 6.2_

- [ ] 8. Update Bottom Sheets
  - Apply new bottom sheet design to all bottom sheets
  - _Requirements: 6.5_

- [ ] 8.1 Update image check bottom sheet
  - Update `lib/features/home/presentation/widgets/bottom_sheets/image_check_bottom_sheet.dart`
  - Apply new bottom sheet component
  - Update button styles
  - Add handle indicator
  - _Requirements: 6.5_

- [ ] 8.2 Update link check bottom sheet
  - Update `lib/features/home/presentation/widgets/bottom_sheets/link_check_bottom_sheet.dart`
  - Apply new bottom sheet component
  - Update input field style
  - Update button styles
  - _Requirements: 6.4, 6.5_

- [ ] 8.3 Update message check bottom sheet
  - Update `lib/features/home/presentation/widgets/bottom_sheets/message_check_bottom_sheet.dart`
  - Apply new bottom sheet component
  - Update input field style
  - Update button styles
  - _Requirements: 6.4, 6.5_

- [ ] 9. Update Scan Result Modals
  - Apply new design to scan result displays
  - _Requirements: 4.1, 6.3, 6.6_

- [ ] 9.1 Update text scan result modal
  - Update `lib/features/home/presentation/widgets/scan_results/text_scan_result_modal.dart`
  - Apply new dialog component
  - Update result card design
  - Update button styles
  - _Requirements: 6.6_

- [ ] 9.2 Update URL scan result modal
  - Update `lib/features/home/presentation/widgets/scan_results/url_scan_result_modal.dart`
  - Apply new dialog component
  - Update result display
  - Update button styles
  - _Requirements: 6.6_

- [ ] 9.3 Update scan loading indicator
  - Update `lib/features/home/presentation/widgets/scan_results/scan_loading_indicator.dart`
  - Use primary60 color for loading indicator
  - Add shimmer effect if applicable
  - _Requirements: 8.4, 8.5_

- [ ] 10. Update App Selection Screen
  - Apply new design to app selection screen
  - _Requirements: 4.1, 4.2, 6.3_

- [ ] 10.1 Update app selection screen UI
  - Update `lib/features/app_protection/presentation/screens/app_selection_screen.dart`
  - Update app list item cards
  - Update search input field style
  - Update selection indicators (checkboxes)
  - Apply proper spacing and typography
  - _Requirements: 4.2, 6.3, 6.4, 7.3_

- [ ] 11. Update Onboarding Widgets
  - Update reusable onboarding widgets with new design
  - _Requirements: 5.1, 5.6, 6.1, 6.2_

- [ ] 11.1 Update onboarding button widget
  - Update `lib/features/onboarding/presentation/widgets/onboarding_button.dart`
  - Use primary button component
  - Ensure full width with proper margins
  - _Requirements: 5.6, 6.1_

- [ ] 11.2 Update feature card widget
  - Update `lib/core/widgets/feature_card.dart`
  - Apply new card design with icon container
  - Use design system spacing and colors
  - _Requirements: 6.3_

- [ ] 11.3 Update permission step card widget
  - Update `lib/core/widgets/permission_step_card.dart`
  - Apply new card design
  - Update icon styling
  - Update text styles
  - _Requirements: 6.3_

- [ ] 12. Add Micro-interactions and Animations
  - Implement smooth animations and transitions throughout the app
  - _Requirements: 8.1, 8.2, 8.3, 8.4, 8.5_

- [ ] 12.1 Add button press animations
  - Add scale animation (0.96) to all buttons on press
  - Duration: 100ms, curve: easeOut
  - _Requirements: 8.1_

- [ ] 12.2 Add card tap animations
  - Add scale animation (0.98) to all tappable cards
  - Add ripple effect
  - Duration: 200ms, curve: easeOut
  - _Requirements: 8.1_

- [ ] 12.3 Add page transition animations
  - Implement slide + fade transition for all page navigations
  - Duration: 300ms, curve: easeInOut
  - _Requirements: 8.2, 8.3_

- [ ] 12.4 Add loading state animations
  - Implement shimmer effect for loading states
  - Use neutral20 and neutral10 colors
  - _Requirements: 8.4, 8.5_

- [ ] 13. Verify Accessibility
  - Test and ensure all accessibility requirements are met
  - _Requirements: 1.7, 7.4, 7.5_

- [ ] 13.1 Verify color contrast ratios
  - Check all text/background combinations meet WCAG AA
  - Use primary90 (#007A68) for text on white backgrounds
  - Ensure contrast ratio >= 4.5:1 for normal text
  - Ensure contrast ratio >= 3:1 for large text
  - _Requirements: 1.7, 7.4_

- [ ] 13.2 Verify font sizes and touch targets
  - Ensure minimum font size 14sp for body text
  - Ensure minimum touch target 48x48 dp
  - Test with large font size settings
  - _Requirements: 7.1, 7.5_

- [ ] 13.3 Test with screen readers
  - Test with TalkBack (Android)
  - Verify semantic labels on all interactive elements
  - Verify logical focus order
  - _Requirements: 7.4_

- [ ] 14. Final Testing and Polish
  - Test the redesigned app on different devices and screen sizes
  - _Requirements: All_

- [ ] 14.1 Test on different screen sizes
  - Test on small phones (< 5.5")
  - Test on medium phones (5.5" - 6.5")
  - Test on large phones (> 6.5")
  - Verify layouts adapt properly
  - _Requirements: All_

- [ ] 14.2 Test all user flows
  - Test onboarding flow (all 4 steps)
  - Test home screen navigation
  - Test quick check features (image, link, message)
  - Test bubble setup flow
  - Test app selection
  - Verify all animations are smooth
  - _Requirements: All_

- [ ] 14.3 Performance testing
  - Verify no frame drops during animations
  - Check app startup time
  - Monitor memory usage
  - _Requirements: 8.1, 8.2, 8.3, 8.4_

- [ ] 14.4 Fix any visual inconsistencies
  - Review all screens for design consistency
  - Fix any spacing or alignment issues
  - Ensure all colors match design system
  - Verify all typography is correct
  - _Requirements: All_
