# Design Document - ShieldNet App Redesign

## Overview

Redesign toàn diện ứng dụng với phong cách hiện đại, tối giản và chuyên nghiệp. Thay đổi từ tone màu tím (#724CDA) sang teal (#00BFA5), rebranding từ ShieldNet sang ShieldNet, và cải thiện toàn bộ UI/UX để mang lại trải nghiệm người dùng tốt hơn.

## Design Philosophy

### Core Principles
1. **Simplicity First**: Giao diện tối giản, tập trung vào nội dung chính
2. **Consistency**: Sử dụng design system nhất quán xuyên suốt app
3. **Accessibility**: Đảm bảo contrast ratio và font sizes phù hợp
4. **Performance**: Animations mượt mà, không ảnh hưởng performance
5. **Trust & Security**: Thiết kế truyền tải cảm giác an toàn, đáng tin cậy

### Visual Style
- **Modern & Clean**: Card-based layout, generous white space
- **Professional**: Màu sắc tinh tế, typography rõ ràng
- **Friendly**: Rounded corners, soft shadows, approachable icons

## Design System

### Color Palette

#### Primary Colors (Teal)
```dart
// Base color
primary: #00BFA5 (0, 191, 165)

// Shades (generated from base)
primary10: #E0F7F4  // Lightest - backgrounds
primary20: #B3EDE5  // Very light - hover states
primary30: #80E0D3  // Light - disabled states
primary40: #4DD4C1  // Medium light
primary50: #1AC9AF  // Medium
primary60: #00BFA5  // Base color
primary70: #00A890  // Medium dark - default buttons
primary80: #00917C  // Dark - pressed states
primary90: #007A68  // Darker - text on light bg
primary95: #006354  // Darkest - emphasis
```

#### Neutral Colors
```dart
// Grays for text and backgrounds
neutral0: #FFFFFF    // Pure white
neutral10: #FAFAFA   // Background
neutral20: #F5F5F5   // Card background
neutral30: #EEEEEE   // Dividers
neutral40: #E0E0E0   // Borders
neutral50: #BDBDBD   // Disabled text
neutral60: #9E9E9E   // Secondary text
neutral70: #757575   // Body text
neutral80: #616161   // Primary text
neutral90: #424242   // Headings
neutral100: #212121  // Emphasis
```

#### Semantic Colors
```dart
// Keep existing semantic colors as they work well
success: #40C58B
warning: #F9BB00
danger: #E14747
info: #2A88F4
```

### Typography

#### Font Family
- Primary: System default (San Francisco on iOS, Roboto on Android)
- Fallback: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto

#### Type Scale
```dart
// Display - for hero sections
display1: 32sp, weight: 800, height: 1.2, letterSpacing: -0.5
display2: 28sp, weight: 800, height: 1.2, letterSpacing: -0.5

// Headings
h1: 24sp, weight: 700, height: 1.3, letterSpacing: -0.3
h2: 20sp, weight: 700, height: 1.3, letterSpacing: -0.2
h3: 18sp, weight: 600, height: 1.4, letterSpacing: 0
h4: 16sp, weight: 600, height: 1.4, letterSpacing: 0

// Body
bodyLarge: 16sp, weight: 400, height: 1.5, letterSpacing: 0.1
bodyMedium: 14sp, weight: 400, height: 1.5, letterSpacing: 0.1
bodySmall: 12sp, weight: 400, height: 1.4, letterSpacing: 0.1

// Labels
labelLarge: 14sp, weight: 600, height: 1.4, letterSpacing: 0.1
labelMedium: 12sp, weight: 600, height: 1.4, letterSpacing: 0.1
labelSmall: 11sp, weight: 500, height: 1.3, letterSpacing: 0.1
```

### Spacing System

Based on 8px grid:
```dart
spacing4: 4px   // Tight spacing
spacing8: 8px   // Small spacing
spacing12: 12px // Compact spacing
spacing16: 16px // Default spacing
spacing24: 24px // Medium spacing
spacing32: 32px // Large spacing
spacing40: 40px // Extra large spacing
spacing48: 48px // Section spacing
spacing64: 64px // Hero spacing
```

### Border Radius

```dart
radiusSmall: 8px    // Small elements (chips, tags)
radiusMedium: 12px  // Default (buttons, inputs)
radiusLarge: 16px   // Cards
radiusXLarge: 20px  // Bottom sheets
radiusXXLarge: 24px // Modals, large cards
radiusFull: 9999px  // Circular (avatars, badges)
```

### Shadows

```dart
// Elevation levels
shadow1: BoxShadow(
  color: Colors.black.withOpacity(0.04),
  blurRadius: 4,
  offset: Offset(0, 2),
)

shadow2: BoxShadow(
  color: Colors.black.withOpacity(0.06),
  blurRadius: 8,
  offset: Offset(0, 4),
)

shadow3: BoxShadow(
  color: Colors.black.withOpacity(0.08),
  blurRadius: 16,
  offset: Offset(0, 8),
)

shadow4: BoxShadow(
  color: Colors.black.withOpacity(0.12),
  blurRadius: 24,
  offset: Offset(0, 12),
)
```

## Component Designs

### Buttons

#### Primary Button
```dart
Container(
  height: 52,
  decoration: BoxDecoration(
    gradient: LinearGradient(
      colors: [primary60, primary80],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    borderRadius: BorderRadius.circular(radiusMedium),
    boxShadow: [shadow2],
  ),
  child: Text(
    style: labelLarge.copyWith(color: Colors.white),
  ),
)
```

#### Secondary Button
```dart
Container(
  height: 52,
  decoration: BoxDecoration(
    color: Colors.transparent,
    border: Border.all(color: primary60, width: 2),
    borderRadius: BorderRadius.circular(radiusMedium),
  ),
  child: Text(
    style: labelLarge.copyWith(color: primary60),
  ),
)
```

#### Text Button
```dart
TextButton(
  style: TextButton.styleFrom(
    foregroundColor: primary60,
    textStyle: labelLarge,
  ),
)
```

### Cards

#### Feature Card
```dart
Container(
  padding: EdgeInsets.all(spacing16),
  decoration: BoxDecoration(
    color: neutral0,
    borderRadius: BorderRadius.circular(radiusLarge),
    border: Border.all(color: neutral30, width: 1),
    boxShadow: [shadow1],
  ),
  child: Row(
    children: [
      // Icon container
      Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: primary10,
          borderRadius: BorderRadius.circular(radiusMedium),
        ),
        child: Icon(icon, color: primary70, size: 24),
      ),
      SizedBox(width: spacing16),
      // Content
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: h4),
            SizedBox(height: spacing4),
            Text(description, style: bodyMedium.copyWith(color: neutral60)),
          ],
        ),
      ),
    ],
  ),
)
```

### Bottom Sheets

```dart
Container(
  decoration: BoxDecoration(
    color: neutral0,
    borderRadius: BorderRadius.vertical(
      top: Radius.circular(radiusXLarge),
    ),
    boxShadow: [shadow4],
  ),
  child: Column(
    children: [
      // Handle
      Container(
        width: 40,
        height: 4,
        margin: EdgeInsets.symmetric(vertical: spacing12),
        decoration: BoxDecoration(
          color: neutral40,
          borderRadius: BorderRadius.circular(radiusFull),
        ),
      ),
      // Content
      Padding(
        padding: EdgeInsets.all(spacing24),
        child: content,
      ),
    ],
  ),
)
```

## Screen Designs

### 1. Splash Screen

**Layout:**
```
┌─────────────────────┐
│                     │
│                     │
│       [LOGO]        │ ← Shield icon in gradient circle
│      ShieldNet      │ ← App name
│                     │
│         ⚪          │ ← Loading indicator
│                     │
│                     │
└─────────────────────┘
```

**Specifications:**
- Background: Gradient from primary60 to primary90
- Logo: 100x100 circle with gradient background (primary10 to primary20)
- Icon: Shield icon, size 60, color white
- App name: display2, color white, weight 800
- Loading: CircularProgressIndicator, color white, size 24
- Animation: Fade in logo (300ms), then show loading

**Implementation Notes:**
- Reduce delay to 300ms (from 500ms)
- Remove subtitle completely
- Add subtle scale animation to logo (0.9 to 1.0)

### 2. Home Screen

**Layout:**
```
┌─────────────────────────────┐
│ ShieldNet          [⚙️]     │ ← Header
├─────────────────────────────┤
│ Hi! 👋                      │
│ Protect yourself from scams │ ← Greeting
│                             │
│ Quick Check                 │ ← Section
│ ┌─────────────────────────┐ │
│ │ 🖼️  Document Scan       │ │
│ │    Extract text...      │ │
│ └─────────────────────────┘ │
│ ┌─────────────────────────┐ │
│ │ 🔗  Link Check          │ │
│ │    Analyze links...     │ │
│ └─────────────────────────┘ │
│ ┌─────────────────────────┐ │
│ │ 💬  Message Scan        │ │
│ │    Scan messages...     │ │
│ └─────────────────────────┘ │
│                             │
│ Bubble Protection           │ ← Section
│ ┌─────────────────────────┐ │
│ │ 🫧  Floating Bubble     │ │
│ │    Quick access...      │ │
│ │    [Setup] / [Active]   │ │
│ └─────────────────────────┘ │
└─────────────────────────────┘
```

**Specifications:**
- Header: height 56, background white, elevation 0
- Logo: h2, weight 700, color neutral90
- Greeting: display2, color neutral90
- Subtitle: bodyLarge, color neutral60
- Section headers: h3, color neutral90, margin bottom spacing16
- Cards: padding spacing16, radius radiusLarge, shadow shadow1
- Icon containers: 48x48, radius radiusMedium, background primary10
- Icons: size 24, color primary70

**Improvements:**
- Add subtle hover/press animation to cards (scale 0.98)
- Add ripple effect on tap
- Improve spacing between sections (spacing40)
- Add status badges for bubble (Active/Setup)

### 3. Onboarding Flow

**Screen 1: Welcome**
```
┌─────────────────────────────┐
│ ●○○○                        │ ← Progress
│                             │
│        [SHIELD ICON]        │ ← Large icon
│                             │
│   Welcome to ShieldNet      │ ← Title
│   Your AI-powered shield    │ ← Subtitle
│   against online scams      │
│                             │
│ ┌─────────────────────────┐ │
│ │ 🧠 Fast Detection       │ │
│ │    Instant AI analysis  │ │
│ └─────────────────────────┘ │
│ ┌─────────────────────────┐ │
│ │ 🔔 Instant Alerts       │ │
│ │    Real-time warnings   │ │
│ └─────────────────────────┘ │
│ ┌─────────────────────────┐ │
│ │ 🔒 Maximum Security     │ │
│ │    Advanced protection  │ │
│ └─────────────────────────┘ │
│                             │
│     [Continue Button]       │
└─────────────────────────────┘
```

**Screen 2: Security**
```
┌─────────────────────────────┐
│ ○●○○                        │
│                             │
│        [LOCK ICON]          │
│                             │
│   100% Private & Secure     │
│   All processing happens    │
│   on your device            │
│                             │
│ ┌─────────────────────────┐ │
│ │ 🚫 No Data Collection   │ │
│ └─────────────────────────┘ │
│ ┌─────────────────────────┐ │
│ │ 📱 Local Processing     │ │
│ └─────────────────────────┘ │
│ ┌─────────────────────────┐ │
│ │ 🔐 100% Private         │ │
│ └─────────────────────────┘ │
│                             │
│     [Continue Button]       │
└─────────────────────────────┘
```

**Screen 3: Features**
```
┌─────────────────────────────┐
│ ○○●○                        │
│                             │
│        [FEATURES ICON]      │
│                             │
│   Powerful Protection       │
│   Everything you need       │
│                             │
│ ┌─────────────────────────┐ │
│ │ 📸 QR Code Scanner      │ │
│ └─────────────────────────┘ │
│ ┌─────────────────────────┐ │
│ │ 🔗 Link Checker         │ │
│ └─────────────────────────┘ │
│ ┌─────────────────────────┐ │
│ │ 💬 Message Scanner      │ │
│ └─────────────────────────┘ │
│ ┌─────────────────────────┐ │
│ │ 🛡️ App Protection       │ │
│ └─────────────────────────┘ │
│                             │
│     [Continue Button]       │
└─────────────────────────────┘
```

**Screen 4: Ready**
```
┌─────────────────────────────┐
│ ○○○●                        │
│                             │
│        [CHECK ICON]         │
│                             │
│   You're All Set!           │
│   Start protecting yourself │
│                             │
│ 🔍 Scan when suspicious     │
│ 🛡️ Monitor protected apps   │
│ 📢 Report scams             │
│                             │
│ 🔒 We never store your data │
│                             │
│   [Get Started Button]      │
└─────────────────────────────┘
```

**Specifications:**
- Progress dots: size 8, spacing 8, active color primary60
- Hero icon: 90x90 container, gradient background
- Title: display1, color neutral90, center aligned
- Subtitle: bodyLarge, color neutral60, center aligned
- Feature cards: same as home screen cards
- Button: primary button, full width, margin spacing24

**Improvements:**
- Add page transition: slide + fade (300ms)
- Add icon animations on page enter
- Improve progress indicator (animated transitions)
- Add skip button (text button, top right)

## Animations & Transitions

### Micro-interactions

#### Button Press
```dart
AnimatedScale(
  scale: _isPressed ? 0.96 : 1.0,
  duration: Duration(milliseconds: 100),
  curve: Curves.easeOut,
)
```

#### Card Tap
```dart
AnimatedContainer(
  duration: Duration(milliseconds: 200),
  transform: Matrix4.identity()..scale(_isPressed ? 0.98 : 1.0),
  curve: Curves.easeOut,
)
```

### Page Transitions

#### Slide + Fade
```dart
PageRouteBuilder(
  transitionDuration: Duration(milliseconds: 300),
  pageBuilder: (context, animation, secondaryAnimation) => page,
  transitionsBuilder: (context, animation, secondaryAnimation, child) {
    const begin = Offset(1.0, 0.0);
    const end = Offset.zero;
    const curve = Curves.easeInOut;
    
    var tween = Tween(begin: begin, end: end).chain(
      CurveTween(curve: curve),
    );
    var fadeTween = Tween<double>(begin: 0.0, end: 1.0);
    
    return SlideTransition(
      position: animation.drive(tween),
      child: FadeTransition(
        opacity: animation.drive(fadeTween),
        child: child,
      ),
    );
  },
)
```

### Loading States

#### Shimmer Effect
```dart
Shimmer.fromColors(
  baseColor: neutral20,
  highlightColor: neutral10,
  child: Container(
    width: double.infinity,
    height: 100,
    decoration: BoxDecoration(
      color: neutral20,
      borderRadius: BorderRadius.circular(radiusLarge),
    ),
  ),
)
```

## Implementation Strategy

### Phase 1: Foundation (Design System)
1. Update color_schemes.dart with new color palette
2. Create typography.dart with text styles
3. Create spacing.dart with spacing constants
4. Create shadows.dart with elevation definitions
5. Update app_theme.dart to use new design system

### Phase 2: Core Components
1. Create/update button components (primary, secondary, text)
2. Create/update card components (feature card, info card)
3. Create/update bottom sheet component
4. Create/update dialog component
5. Create/update input field component

### Phase 3: Screens
1. Update splash screen with new design
2. Update home screen with new layout
3. Update onboarding screens (4 screens)
4. Update bubble setup screens
5. Update other feature screens

### Phase 4: Branding
1. Update translation files (ShieldNet → ShieldNet)
2. Update splash screen text
3. Update home screen header
4. Update metadata files
5. Update manifest files

### Phase 5: Polish
1. Add micro-interactions to buttons and cards
2. Add page transitions
3. Add loading states
4. Test on different screen sizes
5. Test accessibility (contrast, font sizes)

## Testing Strategy

### Visual Testing
- Test on different screen sizes (small, medium, large)
- Test on different Android versions
- Test light mode (dark mode later)
- Verify color contrast ratios
- Verify font sizes are readable

### Interaction Testing
- Test all button states (normal, pressed, disabled)
- Test all animations (smooth, no jank)
- Test page transitions
- Test bottom sheets and dialogs
- Test loading states

### Accessibility Testing
- Verify contrast ratios (WCAG AA)
- Verify font sizes (minimum 14sp for body)
- Verify touch targets (minimum 48x48)
- Test with TalkBack/VoiceOver
- Test with large font sizes

## Design Decisions & Rationale

### Why Teal (#00BFA5)?
- Modern and fresh color
- Associated with trust, security, and technology
- Good contrast with white backgrounds
- Distinct from competitors (many use blue/purple)
- Works well for both light and dark modes

### Why Card-based Layout?
- Clear visual hierarchy
- Easy to scan and understand
- Modern and familiar pattern
- Works well on different screen sizes
- Easy to add/remove features

### Why Minimal Splash Screen?
- Faster perceived load time
- Professional and clean
- Focuses on brand (logo + name)
- Reduces cognitive load
- Industry best practice

### Why 8px Grid System?
- Consistent spacing throughout app
- Easy to maintain and scale
- Aligns with Material Design principles
- Works well on different screen densities
- Reduces decision fatigue for developers

## Accessibility Considerations

### Color Contrast
- All text on backgrounds must meet WCAG AA (4.5:1 for normal text, 3:1 for large text)
- Primary color (#00BFA5) on white: 3.2:1 (OK for large text only)
- Primary70 (#00A890) on white: 3.8:1 (OK for large text)
- Primary90 (#007A68) on white: 5.2:1 (OK for all text)
- Use primary90 for text, primary60 for backgrounds

### Touch Targets
- Minimum 48x48 dp for all interactive elements
- Add padding if visual element is smaller
- Ensure adequate spacing between touch targets

### Font Sizes
- Minimum 14sp for body text
- Minimum 12sp for labels (if necessary)
- Support dynamic type (user can increase font size)

### Screen Reader Support
- Add semantic labels to all interactive elements
- Provide meaningful descriptions for icons
- Ensure logical focus order
- Test with TalkBack (Android) and VoiceOver (iOS)
