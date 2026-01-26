# Requirements Document

## Introduction

Phát triển hệ thống floating bubble với giao diện tương tác nâng cao và khả năng quét nhanh thông qua Accessibility Service. Hệ thống này cung cấp bảo vệ real-time cho các ứng dụng như Zalo, Facebook, Email và trình duyệt với hiệu suất cao và trải nghiệm người dùng mượt mà.

## Glossary

- **Advanced_Bubble**: Floating bubble với giao diện tương tác nâng cao và hiệu ứng động
- **Quick_Scan**: Tính năng quét nhanh sử dụng Accessibility Service thay vì OCR
- **Node_Tree_Traversal**: Quá trình duyệt cây thư mục Node của ứng dụng để trích xuất URL
- **Radar_Effect**: Hiệu ứng sóng âm lan tỏa khi thực hiện quét
- **Menu_Expansion**: Hiệu ứng bung ra các menu con từ bubble chính
- **Overlay_Warning**: Hệ thống cảnh báo phủ toàn màn hình khi phát hiện link nguy hiểm
- **Real_Time_Monitor**: Giám sát real-time các thay đổi văn bản trong trình duyệt
- **Protected_Applications**: Các ứng dụng được bảo vệ (Zalo, Facebook, Email, Browser)

## Requirements

### Requirement 1

**User Story:** Là người dùng, tôi muốn floating bubble có giao diện tương tác đẹp mắt với hiệu ứng xoay 360 độ khi tap, để có trải nghiệm sử dụng thú vị và chuyên nghiệp.

#### Acceptance Criteria

1. WHEN người dùng tap vào Advanced_Bubble, THE Advanced_Bubble SHALL thực hiện hiệu ứng xoay 360 độ
2. WHILE Advanced_Bubble đang xoay, THE Advanced_Bubble SHALL hiển thị Menu_Expansion với các tùy chọn
3. THE Menu_Expansion SHALL bao gồm các tùy chọn: Cài đặt, Lịch sử chặn, Kiểm tra Clipboard, Bật/Tắt bảo vệ
4. THE Advanced_Bubble SHALL có thể kéo di chuyển đến các vị trí khác nhau trên màn hình
5. WHEN người dùng tap ra ngoài menu, THE Menu_Expansion SHALL thu gọn với hiệu ứng mượt mà

### Requirement 2

**User Story:** Là người dùng, tôi muốn có thể nhấn giữ bubble 3 giây để kích hoạt quét nhanh, để kiểm tra các link trong ứng dụng hiện tại một cách nhanh chóng.

#### Acceptance Criteria

1. WHEN người dùng long press Advanced_Bubble trong 3 giây, THE Advanced_Bubble SHALL kích hoạt Quick_Scan
2. WHILE Quick_Scan đang hoạt động, THE Advanced_Bubble SHALL hiển thị Radar_Effect lan tỏa
3. THE Quick_Scan SHALL gọi xuống Android Accessibility Service để thực hiện Node_Tree_Traversal
4. THE Quick_Scan SHALL trích xuất tất cả URL từ thuộc tính text và contentDescription
5. WHEN Quick_Scan hoàn thành, THE Advanced_Bubble SHALL gửi danh sách URL về Flutter qua MethodChannel

### Requirement 3

**User Story:** Là người dùng, tôi muốn hệ thống sử dụng Accessibility Service thay vì OCR để quét nhanh hơn và tiết kiệm pin, để có hiệu suất tối ưu khi sử dụng.

#### Acceptance Criteria

1. THE Quick_Scan SHALL sử dụng Android Accessibility Service thay vì OCR
2. THE Node_Tree_Traversal SHALL duyệt toàn bộ cây thư mục Node của ứng dụng đang mở
3. THE Quick_Scan SHALL sử dụng Regex pattern https?://[^\s]+ để phát hiện URL
4. THE Quick_Scan SHALL chỉ hoạt động trên Protected_Applications (Zalo, Facebook, Email)
5. THE Quick_Scan SHALL hoàn thành trong thời gian dưới 2 giây

### Requirement 4

**User Story:** Là người dùng, tôi muốn hệ thống giám sát real-time khi tôi sử dụng trình duyệt và Google Search, để được bảo vệ ngay lập tức khi gặp link nguy hiểm.

#### Acceptance Criteria

1. WHEN người dùng mở trình duyệt, THE Real_Time_Monitor SHALL kích hoạt chế độ giám sát TYPE_VIEW_TEXT_CHANGED
2. WHEN phát hiện người dùng gõ link, THE Real_Time_Monitor SHALL kiểm tra ngay lập tức với Blacklist
3. WHEN phát hiện người dùng nhấn vào link, THE Real_Time_Monitor SHALL thực hiện kiểm tra bảo mật
4. THE Real_Time_Monitor SHALL hoạt động với các trình duyệt phổ biến (Chrome, Firefox, Edge)
5. THE Real_Time_Monitor SHALL tối ưu hóa để không ảnh hưởng đến hiệu suất trình duyệt

### Requirement 5

**User Story:** Là người dùng, tôi muốn nhận được cảnh báo rõ ràng và có thể quyết định tiếp tục hay không khi gặp link nguy hiểm, để có quyền kiểm soát hành động của mình.

#### Acceptance Criteria

1. WHEN phát hiện link nguy hiểm, THE Advanced_Bubble SHALL đổi sang màu đỏ nhấp nháy
2. THE Advanced_Bubble SHALL gửi notification cảnh báo ngay lập tức
3. IF người dùng vẫn bấm vào link nguy hiểm, THEN THE Overlay_Warning SHALL hiển thị dialog phủ toàn màn hình
4. THE Overlay_Warning SHALL hiển thị mức độ nguy hiểm và thông tin chi tiết về mối đe dọa
5. THE Overlay_Warning SHALL cung cấp tùy chọn "Quay lại" và "Vẫn tiếp tục (không khuyến khích)"

### Requirement 6

**User Story:** Là người dùng, tôi muốn hệ thống kiểm tra link với cả Local Blacklist và API Google Safe Browsing, để có độ chính xác cao nhất trong việc phát hiện mối đe dọa.

#### Acceptance Criteria

1. THE Advanced_Bubble SHALL kiểm tra link với Local Blacklist trước
2. WHERE Local Blacklist không có thông tin, THE Advanced_Bubble SHALL gọi Google Safe Browsing API
3. THE Advanced_Bubble SHALL cache kết quả kiểm tra để tăng tốc độ cho lần sau
4. THE Advanced_Bubble SHALL cập nhật Local Blacklist định kỳ từ server
5. WHEN không có kết nối internet, THE Advanced_Bubble SHALL chỉ sử dụng Local Blacklist

### Requirement 7

**User Story:** Là người dùng, tôi muốn bubble chỉ hiển thị khi tôi đang sử dụng các ứng dụng được bảo vệ, để không bị làm phiền khi sử dụng các ứng dụng khác.

#### Acceptance Criteria

1. WHEN người dùng mở Protected_Applications, THE Advanced_Bubble SHALL hiển thị và kích hoạt
2. WHEN người dùng chuyển sang ứng dụng khác, THE Advanced_Bubble SHALL ẩn đi
3. THE Advanced_Bubble SHALL theo dõi foreground application để tự động điều chỉnh trạng thái
4. THE Advanced_Bubble SHALL duy trì vị trí cuối cùng khi hiển thị lại
5. WHERE người dùng tắt bảo vệ cho ứng dụng cụ thể, THE Advanced_Bubble SHALL không hiển thị trong ứng dụng đó

### Requirement 8

**User Story:** Là người dùng, tôi muốn có thể tùy chỉnh các cài đặt của bubble và xem lịch sử các link đã bị chặn, để quản lý và theo dõi hoạt động bảo vệ.

#### Acceptance Criteria

1. WHEN người dùng chọn "Cài đặt" từ Menu_Expansion, THE Advanced_Bubble SHALL mở màn hình cài đặt
2. THE cài đặt SHALL cho phép tùy chỉnh độ nhạy quét, thời gian long press, và vị trí bubble
3. WHEN người dùng chọn "Lịch sử chặn", THE Advanced_Bubble SHALL hiển thị danh sách các link đã bị chặn
4. THE lịch sử SHALL bao gồm thời gian, ứng dụng, và mức độ nguy hiểm của mỗi link
5. THE Advanced_Bubble SHALL cho phép người dùng xóa lịch sử hoặc whitelist các link cụ thể