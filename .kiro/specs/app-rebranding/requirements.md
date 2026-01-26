# Requirements Document

## Introduction

Redesign toàn diện ứng dụng với phong cách thiết kế mới, bao gồm rebranding từ ShieldNet sang ShieldNet, thay đổi tone màu chủ đạo sang #00BFA5 (teal), và cải thiện toàn bộ UI/UX của app để mang lại trải nghiệm hiện đại, chuyên nghiệp và dễ sử dụng hơn.

## Glossary

- **App**: Ứng dụng Flutter ShieldNet hiện tại
- **ShieldNet**: Tên thương hiệu mới thay thế cho ShieldNet
- **Primary Color**: Màu chủ đạo #00BFA5 (teal/cyan)
- **Design System**: Hệ thống thiết kế bao gồm màu sắc, typography, spacing, components
- **Splash Screen**: Màn hình khởi động đầu tiên khi mở app
- **Theme System**: Hệ thống màu sắc và style của Flutter app
- **Translation Files**: Các file JSON chứa nội dung đa ngôn ngữ (en.json, vi.json)
- **UI Components**: Các widget tái sử dụng như cards, buttons, headers
- **Onboarding Flow**: Luồng giới thiệu app cho người dùng mới
- **Home Screen**: Màn hình chính của app

## Requirements

### Requirement 1: Thiết lập Design System mới với màu #00BFA5

**User Story:** Là người dùng, tôi muốn thấy giao diện app với tone màu teal (#00BFA5) hiện đại và nhất quán xuyên suốt toàn bộ app, để có trải nghiệm thị giác chuyên nghiệp.

#### Acceptance Criteria

1. THE App SHALL sử dụng màu primary #00BFA5 thay vì #724CDA
2. THE App SHALL tạo color palette hoàn chỉnh với các shade (primary10-90) từ #00BFA5
3. THE App SHALL định nghĩa typography system với font sizes, weights, và line heights nhất quán
4. THE App SHALL định nghĩa spacing system (8px grid: 4, 8, 12, 16, 24, 32, 40, 48)
5. THE App SHALL định nghĩa border radius values nhất quán (8, 12, 16, 20, 24)
6. THE App SHALL cập nhật gradient definitions phù hợp với màu primary mới
7. THE App SHALL đảm bảo contrast ratio đạt chuẩn WCAG AA cho accessibility

### Requirement 2: Rebranding từ ShieldNet sang ShieldNet

**User Story:** Là người dùng, tôi muốn thấy thương hiệu "ShieldNet" xuất hiện nhất quán trong toàn bộ app, để nhận diện thương hiệu mới.

#### Acceptance Criteria

1. THE App SHALL thay thế tất cả text "ShieldNet" thành "ShieldNet" trong translation files
2. THE App SHALL cập nhật app title trong splash screen và home screen thành "ShieldNet"
3. THE App SHALL giữ nguyên package name (shieldnet_app) để tránh breaking changes
4. THE App SHALL cập nhật metadata files (README.md, pubspec.yaml description)
5. THE App SHALL cập nhật display name trong manifest files (web, Android, iOS)

### Requirement 3: Redesign Splash Screen

**User Story:** Là người dùng, tôi muốn splash screen đơn giản, nhanh và ấn tượng, để có ấn tượng tốt ngay từ lần đầu mở app.

#### Acceptance Criteria

1. THE Splash Screen SHALL hiển thị logo ShieldNet với icon shield ở giữa màn hình
2. THE Splash Screen SHALL sử dụng gradient background từ #00BFA5 đến shade tối hơn
3. THE Splash Screen SHALL có thời gian delay tối đa 500ms trước khi navigate
4. THE Splash Screen SHALL có fade-in animation mượt mà cho logo (300ms)
5. THE Splash Screen SHALL hiển thị loading indicator tinh tế màu trắng
6. THE Splash Screen SHALL loại bỏ subtitle để giao diện tối giản hơn

### Requirement 4: Redesign Home Screen

**User Story:** Là người dùng, tôi muốn home screen có layout rõ ràng, dễ điều hướng và hiện đại, để dễ dàng truy cập các tính năng chính.

#### Acceptance Criteria

1. THE Home Screen SHALL có header với logo ShieldNet và navigation icons
2. THE Home Screen SHALL sử dụng card-based layout với shadows và rounded corners nhất quán
3. THE Home Screen SHALL nhóm các tính năng theo categories rõ ràng
4. THE Home Screen SHALL sử dụng icons hiện đại và màu sắc phù hợp với design system
5. THE Home Screen SHALL có spacing nhất quán theo 8px grid system
6. THE Home Screen SHALL có micro-interactions khi tap vào cards (scale animation)

### Requirement 5: Redesign Onboarding Flow

**User Story:** Là người dùng mới, tôi muốn onboarding flow trực quan, hấp dẫn và dễ hiểu, để nhanh chóng nắm được cách sử dụng app.

#### Acceptance Criteria

1. THE Onboarding Flow SHALL sử dụng illustrations hoặc icons lớn, rõ ràng
2. THE Onboarding Flow SHALL có progress indicator hiện đại ở top
3. THE Onboarding Flow SHALL sử dụng typography hierarchy rõ ràng (title, subtitle, body)
4. THE Onboarding Flow SHALL có page transitions mượt mà (slide + fade)
5. THE Onboarding Flow SHALL sử dụng màu primary mới cho CTAs và highlights
6. THE Onboarding Flow SHALL có consistent button styles với design system

### Requirement 6: Redesign UI Components

**User Story:** Là người dùng, tôi muốn các UI components (buttons, cards, inputs) có style nhất quán và hiện đại, để app trông chuyên nghiệp.

#### Acceptance Criteria

1. THE App SHALL có primary button style với background #00BFA5 và white text
2. THE App SHALL có secondary button style với outline và transparent background
3. THE App SHALL có card component với consistent shadow, padding, và border radius
4. THE App SHALL có input field style với focus state rõ ràng
5. THE App SHALL có bottom sheet style hiện đại với rounded top corners
6. THE App SHALL có dialog style với backdrop blur effect

### Requirement 7: Cải thiện Typography và Readability

**User Story:** Là người dùng, tôi muốn text dễ đọc với hierarchy rõ ràng, để dễ dàng tiếp nhận thông tin.

#### Acceptance Criteria

1. THE App SHALL sử dụng font size tối thiểu 14sp cho body text
2. THE App SHALL có line height tối thiểu 1.5 cho body text
3. THE App SHALL sử dụng font weights phân biệt rõ ràng (400, 500, 600, 700, 800)
4. THE App SHALL có text color contrast ratio đạt WCAG AA standard
5. THE App SHALL giới hạn line length tối đa 70 characters cho readability

### Requirement 8: Tối ưu hóa Animations và Transitions

**User Story:** Là người dùng, tôi muốn animations mượt mà và có mục đích, để app cảm thấy responsive và polished.

#### Acceptance Criteria

1. THE App SHALL sử dụng duration 200-300ms cho micro-interactions
2. THE App SHALL sử dụng easing curves phù hợp (easeOut, easeInOut)
3. THE App SHALL có page transitions nhất quán (slide + fade)
4. THE App SHALL có loading states với skeleton screens hoặc shimmer effects
5. THE App SHALL tránh animations quá phức tạp gây giảm performance
