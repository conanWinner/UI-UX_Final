# Text Scan Feature - TODO

## Trạng thái hiện tại: ⏸️ ĐANG TẠM DỪNG

Chức năng quét text hiện đang được comment lại và chưa sử dụng.

## Khi nào cần kích hoạt lại:

### 1. Cập nhật TextScanService
File: `lib/features/home/data/services/text_scan_service.dart`

**Hiện tại:** Đang dùng mock API (phân tích local)

**Cần làm:** Tích hợp với Custom API
```dart
// TODO: Replace mock API with Custom API call
// API endpoint: http://113.160.225.173:8001/infer/
// Similar to UrlScanService implementation
```

### 2. Kích hoạt UI trong HomePage
File: `lib/features/home/presentation/home_page.dart`

**Tìm dòng:** `// TODO: Uncomment when text scan is ready`

**Hành động:**
1. Uncomment phần Row với 2 cards (Image Check + Link Check)
2. Xóa phần "Temporary: Only Link Check (centered)"

### 3. Các file liên quan:

#### Đã sẵn sàng (không cần sửa):
- ✅ `lib/features/home/data/models/text_scan_result.dart` - Model
- ✅ `lib/features/home/presentation/text_scan_flow.dart` - Flow logic
- ✅ `lib/features/home/presentation/widgets/scan_results/text_scan_result_modal.dart` - UI modal
- ✅ `lib/features/home/presentation/widgets/bottom_sheets/image_check_bottom_sheet.dart` - Input UI

#### Cần cập nhật:
- ⚠️ `lib/features/home/data/services/text_scan_service.dart` - Thay mock bằng Custom API

### 4. Kiểm tra trước khi kích hoạt:

- [ ] Custom API hỗ trợ text scan endpoint
- [ ] Test API response format
- [ ] Cập nhật TextScanService để gọi API thật
- [ ] Test flow hoàn chỉnh
- [ ] Uncomment UI trong HomePage

---

## Ghi chú kỹ thuật:

**Custom API hiện tại:**
- URL: `http://113.160.225.173:8001/infer/`
- Đang dùng cho: URL scan (qua SafeBrowsingClient)
- Cần kiểm tra: Có hỗ trợ text scan không?

**Kiến trúc tương tự UrlScanService:**
```
TextScanService → Custom API → TextScanResult
```

---

Cập nhật: 2026-03-09
