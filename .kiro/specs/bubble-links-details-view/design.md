# Design Document

## Overview

This design outlines the implementation of a links details view system that allows users to click the bubble to see all links from the current scan session, with individual detail views for each link showing safety analysis.

## Architecture

### High-Level Flow
1. User performs long press on bubble → Links are scanned
2. User clicks bubble → Links list popup appears
3. User clicks "Chi tiết" on any link → Detailed analysis popup appears
4. User can navigate back to list or dismiss entirely

### Component Structure
```
FloatingBubbleService (Android)
├── LinksListPopup (Native Android UI)
│   ├── Link items with safety badges
│   └── "Chi tiết" buttons
├── LinkDetailsPopup (Native Android UI)
│   ├── Safety analysis display
│   └── Recommendation text
└── LinkSafetyAnalyzer (Analysis logic)
```

## Components and Interfaces

### 1. LinksListPopup (Android)
**Purpose**: Display list of scanned links with summary

**Key Methods**:
- `show(links: List<LinkScanResult>)` - Display the popup with links
- `dismiss()` - Hide the popup
- `onDetailsClick(link: LinkScanResult)` - Handle details button click

**UI Elements**:
- Header with scan summary (e.g., "Tìm thấy 5 link: 3 an toàn, 2 nguy hiểm")
- RecyclerView with link items
- Each item shows: URL (truncated), context, safety badge, "Chi tiết" button
- Close button and background dimming

### 2. LinkDetailsPopup (Android)
**Purpose**: Show detailed safety analysis for individual links

**Key Methods**:
- `show(link: LinkScanResult, analysis: SafetyAnalysis)` - Display detailed analysis
- `dismiss()` - Hide and return to list view
- `generateAnalysis(url: String)` - Create safety analysis

**UI Elements**:
- Full URL display
- Safety status with color coding (🟢 Safe, 🟡 Warning, 🔴 Dangerous)
- Analysis sections:
  - Security (HTTPS/HTTP)
  - Suspicious keywords
  - Domain reputation
  - URL characteristics
- Recommendations section
- Back button to return to list

### 3. LinkSafetyAnalyzer (Android)
**Purpose**: Analyze links and provide detailed safety assessment

**Key Methods**:
- `analyzeSafety(url: String): SafetyAnalysis`
- `checkHttpsSecurity(url: String): SecurityCheck`
- `detectSuspiciousKeywords(url: String): List<String>`
- `checkDomainReputation(url: String): ReputationCheck`
- `analyzeUrlCharacteristics(url: String): UrlCharacteristics`

### 4. Data Models

```kotlin
data class LinkScanResult(
    val url: String,
    val context: String,
    val isSafe: Boolean,
    val riskLevel: String, // "safe", "warning", "dangerous"
    val position: Rect? = null
)

data class SafetyAnalysis(
    val url: String,
    val overallStatus: SafetyStatus,
    val securityCheck: SecurityCheck,
    val suspiciousKeywords: List<String>,
    val domainReputation: ReputationCheck,
    val urlCharacteristics: UrlCharacteristics,
    val recommendations: List<String>
)

data class SecurityCheck(
    val isHttps: Boolean,
    val hasValidCertificate: Boolean,
    val description: String
)

data class ReputationCheck(
    val isTrustedDomain: Boolean,
    val isKnownMalicious: Boolean,
    val domainAge: String?,
    val description: String
)

data class UrlCharacteristics(
    val isShortened: Boolean,
    val isSuspiciouslyLong: Boolean,
    val hasSpecialCharacters: Boolean,
    val description: String
)

enum class SafetyStatus {
    SAFE, WARNING, DANGEROUS
}
```

## Data Models

### Current Scan Session Storage
- Store scan results in memory within FloatingBubbleService
- Clear results when new scan is performed
- No persistent storage needed (session-only data)

### Analysis Caching
- Cache analysis results for the current session to avoid re-computation
- Clear cache when new scan starts

## Error Handling

### Network/Analysis Errors
- Graceful degradation when analysis fails
- Show basic safety assessment even if detailed analysis unavailable
- Display error messages in user-friendly Vietnamese

### UI Error Handling
- Handle cases where no links are available
- Manage popup dismissal during app switching
- Handle memory constraints on low-end devices

### Edge Cases
- Very long URLs (>200 characters)
- Links with special characters or encoding
- Multiple popups open simultaneously
- Screen rotation during popup display

## Testing Strategy

### Unit Tests
- LinkSafetyAnalyzer logic testing
- Data model validation
- URL parsing and analysis functions

### Integration Tests
- Popup display and dismissal
- Navigation between list and details views
- Data flow from scan to display

### UI Tests
- User interaction flows
- Accessibility compliance
- Different screen sizes and orientations

### Manual Testing Scenarios
1. **Basic Flow**: Long press → scan → click bubble → view list → click details
2. **Multiple Links**: Test with 5+ links of different safety levels
3. **Edge Cases**: Very long URLs, special characters, no context
4. **Error Handling**: Network issues, analysis failures
5. **Performance**: Large number of links (10+)

## Implementation Notes

### Performance Considerations
- Lazy loading of detailed analysis (only when details clicked)
- Efficient RecyclerView for link list
- Memory management for popup views

### Accessibility
- Screen reader support for all UI elements
- High contrast mode compatibility
- Touch target size compliance (48dp minimum)

### Localization
- All text in Vietnamese
- RTL layout support (future consideration)
- Cultural considerations for safety messaging

### Integration Points
- FloatingBubbleService click handling
- ScreenTextScanner result processing
- Existing popup management system