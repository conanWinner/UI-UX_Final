# Tài liệu Yêu cầu

## Giới thiệu

Feature `ocr-screen-scan` thay thế `UnifiedAccessibilityService` bằng MediaProjection API kết hợp ML Kit OCR để đọc nội dung màn hình trong app ShieldNet. Mục tiêu chính là giúp ShieldNet hoạt động bình thường trên các app ngân hàng (MB Bank, Vietcombank, v.v.) vốn phát hiện và chặn Accessibility Service. Khi người dùng nhấn giữ bubble, hệ thống sẽ chụp màn hình, cho phép người dùng chọn vùng cần quét, thực hiện OCR, làm sạch text, rồi gửi lên API để phân tích.

## Bảng thuật ngữ

- **OCR_Service**: Service Kotlin xử lý chụp màn hình qua MediaProjection và nhận dạng text qua ML Kit
- **Bubble_Service**: `FloatingBubbleService.kt` — service hiển thị và xử lý tương tác với floating bubble
- **Crop_Overlay**: Màn hình Flutter hiển thị preview ảnh chụp và cho phép người dùng kéo để chọn vùng scan
- **Text_Cleaner**: Module làm sạch text OCR (bỏ ký tự không phải ASCII, normalize whitespace, extract URL)
- **Scan_API**: API backend nhận text + URLs và trả về kết quả phân tích an toàn
- **MediaProjection**: Android API cho phép chụp màn hình mà không cần Accessibility Service
- **UsageStatsManager**: Android API dùng để detect app đang chạy foreground (giữ nguyên)
- **Permission_Screen**: Màn hình Flutter hướng dẫn người dùng cấp quyền cần thiết

## Yêu cầu

### Yêu cầu 1: Chụp màn hình qua MediaProjection

**User Story:** Là người dùng ShieldNet, tôi muốn app chụp màn hình khi tôi nhấn giữ bubble, để nội dung màn hình được đọc mà không cần Accessibility Service.

#### Tiêu chí chấp nhận

1. WHEN người dùng nhấn giữ bubble trong 3 giây, THE Bubble_Service SHALL khởi động luồng chụp màn hình qua MediaProjection API
2. WHEN MediaProjection permission chưa được cấp, THE OCR_Service SHALL hiển thị popup hệ thống yêu cầu quyền "Cho phép chụp màn hình"
3. WHEN người dùng từ chối MediaProjection permission, THE OCR_Service SHALL hủy luồng scan và mở khóa bubble để người dùng thử lại
4. WHEN MediaProjection permission được cấp, THE OCR_Service SHALL chụp màn hình hiện tại và trả về bitmap trong vòng 2 giây
5. IF MediaProjection API trả về lỗi, THEN THE OCR_Service SHALL ghi log lỗi và mở khóa bubble

### Yêu cầu 2: Giao diện chọn vùng crop

**User Story:** Là người dùng, tôi muốn chọn vùng cụ thể trên màn hình để OCR, để chỉ đọc phần nội dung tôi quan tâm thay vì toàn bộ màn hình.

#### Tiêu chí chấp nhận

1. WHEN bitmap chụp màn hình sẵn sàng, THE Crop_Overlay SHALL hiển thị preview ảnh toàn màn hình với khung chọn vùng mặc định chiếm 80% diện tích trung tâm
2. WHEN người dùng kéo 4 góc của khung chọn, THE Crop_Overlay SHALL cập nhật vùng chọn theo thời gian thực
3. WHEN người dùng kéo toàn bộ khung chọn, THE Crop_Overlay SHALL di chuyển khung mà không thay đổi kích thước
4. WHEN người dùng nhấn nút "Quét vùng này", THE Crop_Overlay SHALL trả về tọa độ vùng chọn (x, y, width, height) cho OCR_Service
5. WHEN người dùng nhấn nút "Hủy", THE Crop_Overlay SHALL đóng và mở khóa bubble
6. THE Crop_Overlay SHALL hiển thị kích thước vùng chọn hiện tại (pixel) để người dùng tham khảo

### Yêu cầu 3: Nhận dạng text bằng ML Kit OCR

**User Story:** Là người dùng, tôi muốn app đọc chính xác text trong vùng tôi chọn, để nội dung được trích xuất đúng.

#### Tiêu chí chấp nhận

1. WHEN tọa độ vùng crop được xác nhận, THE OCR_Service SHALL crop bitmap theo tọa độ đó và chạy ML Kit Text Recognition
2. WHEN ML Kit trả về kết quả, THE OCR_Service SHALL trích xuất toàn bộ text theo thứ tự từ trên xuống dưới, trái sang phải
3. WHEN vùng crop không chứa text nào, THE OCR_Service SHALL thông báo "Không tìm thấy text trong vùng đã chọn" và mở khóa bubble
4. IF ML Kit OCR gặp lỗi, THEN THE OCR_Service SHALL ghi log lỗi, thông báo người dùng và mở khóa bubble
5. THE OCR_Service SHALL hoàn thành nhận dạng text trong vòng 3 giây kể từ khi nhận bitmap

### Yêu cầu 4: Làm sạch và chuẩn hóa text

**User Story:** Là người dùng, tôi muốn text được làm sạch trước khi gửi lên API, để kết quả phân tích chính xác hơn.

#### Tiêu chí chấp nhận

1. WHEN OCR trả về raw text, THE Text_Cleaner SHALL loại bỏ tất cả ký tự không phải ASCII (giữ lại chữ cái, số, dấu câu cơ bản và ký tự tiếng Việt có dấu)
2. WHEN raw text chứa nhiều khoảng trắng liên tiếp hoặc ký tự xuống dòng thừa, THE Text_Cleaner SHALL normalize thành một khoảng trắng đơn
3. WHEN raw text chứa URL, THE Text_Cleaner SHALL extract tất cả URL bằng regex pattern `https?://[^\s]+` và `www\.[^\s]+`
4. THE Text_Cleaner SHALL trả về object gồm `cleanedText` (string đã làm sạch) và `extractedUrls` (danh sách URL)
5. WHEN cleanedText sau khi làm sạch có độ dài dưới 3 ký tự, THE Text_Cleaner SHALL coi là không có nội dung hữu ích và trả về kết quả rỗng

### Yêu cầu 5: Gửi dữ liệu lên API và hiển thị kết quả

**User Story:** Là người dùng, tôi muốn kết quả phân tích được hiển thị ngay sau khi quét, để biết nội dung màn hình có an toàn không.

#### Tiêu chí chấp nhận

1. WHEN Text_Cleaner trả về cleanedText hoặc extractedUrls không rỗng, THE Bubble_Service SHALL gửi dữ liệu lên Scan_API theo định dạng hiện tại (giống flow Accessibility Service cũ)
2. WHEN Scan_API trả về kết quả, THE Bubble_Service SHALL hiển thị kết quả qua ScanResultPopup hiện có
3. WHEN Scan_API không phản hồi trong 20 giây, THE Bubble_Service SHALL hủy request, hiển thị thông báo lỗi và mở khóa bubble
4. IF Scan_API trả về lỗi HTTP, THEN THE Bubble_Service SHALL hiển thị thông báo lỗi cụ thể và mở khóa bubble
5. WHEN quét hoàn thành (thành công hoặc thất bại), THE Bubble_Service SHALL mở khóa bubble để người dùng có thể quét lại

### Yêu cầu 6: Xóa bỏ Accessibility Service

**User Story:** Là developer, tôi muốn loại bỏ hoàn toàn UnifiedAccessibilityService khỏi app, để app không bị các app ngân hàng phát hiện và chặn.

#### Tiêu chí chấp nhận

1. THE App SHALL xóa `UnifiedAccessibilityService.kt` và tất cả tham chiếu đến class này
2. THE App SHALL xóa khai báo `UnifiedAccessibilityService` khỏi `AndroidManifest.xml`
3. THE App SHALL xóa file cấu hình `res/xml/unified_accessibility_config.xml`
4. THE App SHALL xóa permission `BIND_ACCESSIBILITY_SERVICE` khỏi manifest
5. THE App SHALL giữ nguyên `UsageStatsManager` để detect foreground app và hiển thị bubble đúng app

### Yêu cầu 7: Cập nhật màn hình setup permission

**User Story:** Là người dùng mới, tôi muốn được hướng dẫn cấp đúng các quyền cần thiết cho tính năng mới, để setup app dễ dàng.

#### Tiêu chí chấp nhận

1. THE Permission_Screen SHALL xóa bước yêu cầu Accessibility Permission khỏi setup flow
2. THE Permission_Screen SHALL thêm hướng dẫn về Screen Capture (MediaProjection) thay thế, giải thích lý do cần quyền này
3. WHEN người dùng hoàn thành cấp quyền Overlay và UsageStats, THE Permission_Screen SHALL cho phép tiến hành bước tiếp theo
4. THE Permission_Screen SHALL hiển thị trạng thái "Quyền chụp màn hình sẽ được yêu cầu khi bạn nhấn giữ bubble lần đầu"
5. IF người dùng đang nâng cấp từ phiên bản cũ có Accessibility Permission, THEN THE App SHALL không yêu cầu lại quyền đó và tiếp tục hoạt động bình thường
