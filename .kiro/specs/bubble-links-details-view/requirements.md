# Requirements Document

## Introduction

This feature enables users to view a list of links from the current scan session when clicking the bubble, with detailed analysis for each link explaining why it's considered safe or dangerous. This only shows links from the most recent scan, not historical data.

## Glossary

- **Bubble**: The floating overlay button that appears when users are in protected apps
- **Link Scanner**: The system that scans all links on the current screen
- **Safety Analysis**: The detailed explanation of why a link is considered safe or dangerous
- **Links List View**: The popup/overlay that shows all scanned links
- **Details View**: The detailed analysis popup for individual links

## Requirements

### Requirement 1

**User Story:** As a user, I want to click the bubble to see links from the current scan, so that I can review what links were found during the most recent scan operation

#### Acceptance Criteria

1. WHEN the user clicks the bubble after a link scan, THE system SHALL display a popup showing links from the current scan session
2. THE popup SHALL show a summary of current scan results (e.g., "Found 5 links: 3 safe, 2 dangerous")
3. THE popup SHALL list each link from the current scan with its URL, context text, and safety status
4. THE popup SHALL be dismissible by clicking outside or using a close button
5. THE popup SHALL handle long URLs by truncating them appropriately
6. THE popup SHALL only show data from the most recent scan operation, not historical scans

### Requirement 2

**User Story:** As a user, I want to see a "Details" button next to each link, so that I can get more information about why it's safe or dangerous

#### Acceptance Criteria

1. THE system SHALL display a "Chi tiết" (Details) button next to each link in the list
2. WHEN the user clicks the "Chi tiết" button, THE system SHALL open a detailed analysis popup
3. THE details button SHALL be clearly visible and accessible for each link
4. THE details button SHALL be disabled if no analysis is available for that link
5. THE system SHALL handle multiple detail views being opened simultaneously

### Requirement 3

**User Story:** As a user, I want to see detailed analysis of why a link is safe or dangerous, so that I can make informed decisions about clicking it

#### Acceptance Criteria

1. THE details popup SHALL show the complete URL of the analyzed link
2. THE details popup SHALL display safety indicators (safe/warning/dangerous) with appropriate colors
3. THE details popup SHALL list specific reasons for the safety assessment including:
   - HTTPS/HTTP security status
   - Suspicious keywords detection
   - Domain reputation analysis
   - URL shortening service detection
   - URL length analysis
4. THE details popup SHALL provide actionable recommendations (e.g., "Avoid clicking", "Safe to visit")
5. THE details popup SHALL be dismissible and return to the links list view

### Requirement 4

**User Story:** As a user, I want the interface to be intuitive and responsive, so that I can quickly navigate between the links list and individual details

#### Acceptance Criteria

1. THE system SHALL maintain the current scan results state when returning from details view
2. THE system SHALL clear the links list when a new scan is performed
3. THE system SHALL handle screen rotation and different screen sizes appropriately
4. THE system SHALL provide visual feedback for user interactions (button presses, loading states)
5. THE system SHALL support accessibility features for users with disabilities

### Requirement 5

**User Story:** As a user, I want to see contextual information about each link, so that I can understand where the link appeared on the screen

#### Acceptance Criteria

1. THE system SHALL display the surrounding text context for each link
2. THE system SHALL truncate long context text while preserving readability
3. THE system SHALL highlight the actual link within the context text
4. THE system SHALL show the position or source of the link when available
5. THE system SHALL handle cases where context is not available gracefully