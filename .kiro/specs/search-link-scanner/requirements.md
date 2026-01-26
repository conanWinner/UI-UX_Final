# Requirements Document

## Introduction

Chức năng Search Link Scanner hoạt động như một lớp bảo vệ nền khi người dùng tìm kiếm trên Google. Hệ thống sử dụng Accessibility Service để tự động phát hiện và quét tất cả các link trong kết quả tìm kiếm Google, sau đó hiển thị cảnh báo trực quan ngay trên màn hình Google để cảnh báo người dùng về các link nguy hiểm như phishing, malware hoặc lừa đảo.

## Glossary

- **Search_Link_Scanner**: Hệ thống quét và phân tích độ an toàn của các link trong kết quả tìm kiếm
- **Link_Safety_Indicator**: Biểu tượng hoặc nhãn hiển thị mức độ an toàn của link (Safe, Warning, Dangerous)
- **Google_Search_Results**: Trang kết quả tìm kiếm từ Google Search app hoặc Google trên trình duyệt web
- **Overlay_Warning**: Cảnh báo được hiển thị đè lên giao diện Google Search để cảnh báo link nguy hiểm
- **Accessibility_Service**: Dịch vụ Android cho phép ứng dụng đọc và tương tác với nội dung màn hình
- **Real_Time_Scanning**: Quá trình quét link ngay khi chúng xuất hiện trên màn hình
- **Safety_Database**: Cơ sở dữ liệu chứa thông tin về độ an toàn của các domain và URL

## Requirements

### Requirement 1

**User Story:** Là người dùng, tôi muốn thấy cảnh báo an toàn cho tất cả các link trong kết quả tìm kiếm Google, để tôi có thể tránh truy cập vào các trang web nguy hiểm mà không cần rời khỏi Google.

#### Acceptance Criteria

1. WHEN người dùng mở Google Search và tìm kiếm, THE Search_Link_Scanner SHALL tự động phát hiện và quét tất cả các link trong kết quả
2. WHILE quá trình quét đang diễn ra, THE Search_Link_Scanner SHALL hoạt động trong nền mà không làm gián đoạn trải nghiệm Google Search
3. WHEN một link được xác định là nguy hiểm, THE Search_Link_Scanner SHALL hiển thị Overlay_Warning màu đỏ với text "Not Safe" ngay bên cạnh link đó trên Google
4. WHEN một link được xác định là cảnh báo, THE Search_Link_Scanner SHALL hiển thị Overlay_Warning màu vàng với text "Warning" bên cạnh link đó
5. THE Search_Link_Scanner SHALL hoàn thành việc quét và hiển thị cảnh báo trong vòng 2 giây kể từ khi Google_Search_Results được tải

### Requirement 2

**User Story:** Là người dùng, tôi muốn hệ thống tự động cập nhật cảnh báo khi tôi cuộn trang Google Search hoặc tải thêm kết quả, để tôi luôn được bảo vệ với các link mới xuất hiện mà không cần rời khỏi Google.

#### Acceptance Criteria

1. WHEN người dùng cuộn trang Google_Search_Results, THE Search_Link_Scanner SHALL phát hiện các link mới xuất hiện
2. WHEN Google tải thêm kết quả tìm kiếm (infinite scroll), THE Search_Link_Scanner SHALL tự động quét và hiển thị Overlay_Warning cho các link mới
3. THE Search_Link_Scanner SHALL duy trì hiệu suất ổn định khi xử lý nhiều link cùng lúc trên Google
4. WHILE đang quét link mới, THE Search_Link_Scanner SHALL không làm gián đoạn việc cuộn trang hoặc tương tác với Google Search

### Requirement 3

**User Story:** Là người dùng, tôi muốn có thể bật/tắt chức năng quét link Google và tùy chỉnh mức độ cảnh báo từ app ShieldNet, để tôi có thể kiểm soát cách thức hoạt động khi tìm kiếm trên Google.

#### Acceptance Criteria

1. THE Search_Link_Scanner SHALL cung cấp toggle trong app ShieldNet để bật/tắt chức năng quét Google Search
2. WHEN chức năng bị tắt trong ShieldNet, THE Search_Link_Scanner SHALL ngừng hiển thị tất cả Overlay_Warning trên Google
3. THE Search_Link_Scanner SHALL cho phép người dùng chọn mức độ cảnh báo trong ShieldNet (chỉ nguy hiểm, hoặc bao gồm cả cảnh báo)
4. WHEN người dùng thay đổi cài đặt trong ShieldNet, THE Search_Link_Scanner SHALL áp dụng ngay lập tức cho Google Search mà không cần khởi động lại

### Requirement 4

**User Story:** Là người dùng, tôi muốn nhận được thông báo chi tiết về lý do tại sao một link trên Google được đánh dấu là nguy hiểm, để tôi có thể hiểu rõ hơn về các rủi ro trước khi quyết định có truy cập hay không.

#### Acceptance Criteria

1. WHEN người dùng tap vào Overlay_Warning trên Google Search, THE Search_Link_Scanner SHALL hiển thị popup với thông tin chi tiết về nguy cơ
2. THE Search_Link_Scanner SHALL hiển thị loại nguy cơ cụ thể (phishing, malware, spam, lừa đảo) trong popup
3. THE Search_Link_Scanner SHALL cung cấp gợi ý hành động cho người dùng (tránh truy cập, báo cáo link, xem thêm thông tin)
4. IF link được người dùng cho là báo cáo sai, THEN THE Search_Link_Scanner SHALL cho phép gửi phản hồi từ popup

### Requirement 5

**User Story:** Là người dùng, tôi muốn hệ thống hoạt động khi tôi tìm kiếm trên Google bằng nhiều ứng dụng khác nhau, để tôi được bảo vệ bất kể tôi sử dụng Google Search app hay trình duyệt nào.

#### Acceptance Criteria

1. THE Search_Link_Scanner SHALL hỗ trợ Google Search app chính thức trên Android
2. THE Search_Link_Scanner SHALL hỗ trợ Google Search trên Chrome browser
3. THE Search_Link_Scanner SHALL hỗ trợ Google Search trên các trình duyệt phổ biến khác (Firefox, Edge, Samsung Internet)
4. WHEN phát hiện người dùng đang tìm kiếm Google trên ứng dụng không được hỗ trợ, THE Search_Link_Scanner SHALL gửi notification thông báo về giới hạn này