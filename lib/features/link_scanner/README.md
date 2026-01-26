# Link Scanner - Auto Scan Google Search

## Tính năng:
- ✅ Tự động quét link khi search trên Google (giống extension)
- ✅ Hiển thị overlay cảnh báo link nguy hiểm trực tiếp trên màn hình
- ✅ Hỗ trợ nhiều browser: Google Search app, Chrome, Firefox, Edge, Samsung Internet
- ✅ Mock data để test

## Cách test:

### 1. Setup (chỉ làm 1 lần):

#### Bước 1: Build và cài đặt app
```bash
flutter run
```

#### Bước 2: Cấp quyền Accessibility
1. Vào Home → Tap "Link Scanner Test"
2. Tap "Request Permission" → Mở Accessibility Settings
3. Tìm "LinkScannerAccessibilityService" hoặc "ShieldNet Link Scanner"
4. **Enable service**
5. Quay lại app → Tap "Refresh Status" → Xem "Active: true"

#### Bước 3: Cấp quyền Overlay (quan trọng!)
1. Vào Settings → Apps → ShieldNet
2. Tìm "Display over other apps" hoặc "Draw over other apps"
3. **Enable permission**

**LƯU Ý**: Nếu không có quyền overlay, app sẽ không hiển thị cảnh báo trên màn hình!

### 2. Test trên Google Search:

#### Option 1: Google Search App (khuyến nghị)
1. Mở **Google Search app** (app tìm kiếm chính của Google)
2. Tìm kiếm: `clubvegaming`
3. Đợi vài giây → Sẽ thấy **overlay cảnh báo màu đỏ** "⚠️ DANGEROUS" xuất hiện bên cạnh link
4. Notification cũng sẽ xuất hiện: "⚠️ DANGEROUS Link Detected"

#### Option 2: Chrome Browser
1. Mở **Chrome**
2. Vào google.com
3. Tìm kiếm: `clubvegaming`
4. Đợi vài giây → Sẽ thấy overlay cảnh báo

#### Option 3: Các browser khác
- Firefox, Edge, Samsung Internet cũng được hỗ trợ tương tự

### 3. Test với các từ khóa khác:

| Từ khóa | Kết quả mong đợi | Màu overlay |
|---------|------------------|-------------|
| `clubvegaming` | DANGEROUS | 🔴 Đỏ |
| `free money` | WARNING | 🟠 Cam |
| `win prize` | WARNING | 🟠 Cam |
| `google.com` | SAFE | Không hiển thị |
| `test.tk` | DANGEROUS | 🔴 Đỏ |

### 4. Kiểm tra overlay hoạt động:
- Overlay sẽ xuất hiện **bên cạnh link** trong kết quả tìm kiếm
- Khi cuộn trang, overlay sẽ tự động cập nhật vị trí
- Khi rời khỏi Google Search, overlay sẽ tự động ẩn

## Mock Data:
- `clubvegaming.com` → DANGEROUS (Phishing site)
- `.tk`, `.ml`, `.ga`, `.cf`, `.gq` domains → DANGEROUS (High-risk TLDs)
- URLs chứa `promo`, `free`, `win`, `prize`, `verify` → WARNING
- Còn lại → SAFE (không hiển thị gì)

## Troubleshooting:

### Vấn đề: Không thấy overlay cảnh báo
**Giải pháp:**
1. Kiểm tra quyền Accessibility đã enable chưa
2. **Kiểm tra quyền Overlay/Draw over other apps đã enable chưa** (quan trọng!)
3. Thử tắt và bật lại service trong Accessibility Settings
4. Restart app

### Vấn đề: Service không active
**Giải pháp:**
1. Vào Settings → Accessibility
2. Tìm "LinkScannerAccessibilityService"
3. Tắt rồi bật lại
4. Quay lại app và refresh status

### Vấn đề: Chỉ thấy notification, không thấy overlay
**Giải pháp:**
1. Đây là do thiếu quyền overlay
2. Vào Settings → Apps → ShieldNet → Display over other apps
3. Enable permission
4. Thử lại

## Logs để debug:
```bash
adb logcat | grep -E "LinkScanner|URLDetection|SafetyAnalyzer|OverlayWarning"
```

Sẽ thấy:
- `Processing URL: ...`
- `Detected X URLs in current view`
- `⚠️ Dangerous URL detected: ...`
- `✅ Safe URL: ...`
- `Overlay shown for ... with status ...`

## Các thay đổi đã thực hiện:

### 1. Sửa method channel name
- Đã sửa từ `com.example.antiscam_mobile/link_scanner` → `com.example.shieldnet_app/link_scanner`

### 2. Tạo các class Kotlin còn thiếu:
- ✅ `URLDetectionEngine.kt` - Phát hiện URL trong accessibility tree
- ✅ `SafetyAnalyzer.kt` - Phân tích độ an toàn của URL
- ✅ `OverlayWarningManager.kt` - Quản lý overlay cảnh báo

### 3. Cập nhật accessibility config:
- Thêm `typeViewScrolled` để detect scroll events
- Bỏ giới hạn `packageNames` để hỗ trợ nhiều browser
- Thêm flags để retrieve interactive windows

### 4. Thêm kiểm tra overlay permission:
- MainActivity giờ sẽ yêu cầu overlay permission khi enable link scanning

## Lưu ý quan trọng:
- **Overlay permission là BẮT BUỘC** để hiển thị cảnh báo trên màn hình
- Service cần được enable trong Accessibility Settings
- Chỉ hoạt động khi tìm kiếm trên Google (không phải các trang web khác)

